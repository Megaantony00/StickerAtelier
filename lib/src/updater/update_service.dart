import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import 'update_config.dart';
import 'update_models.dart';

class UpdateException implements Exception {
  UpdateException(this.message);

  final String message;

  @override
  String toString() => message;
}

class UpdateService {
  UpdateService({HttpClient? client}) : _client = client;

  final HttpClient? _client;
  final MethodChannel _channel = const MethodChannel(updateMethodChannel);

  Future<String> currentVersion() async {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  }

  Future<List<AppRelease>> fetchReleases({String? manifestUrl}) async {
    final url = (manifestUrl ?? defaultUpdateManifestUrl).trim();
    if (url.isEmpty) {
      throw UpdateException('Update manifest URL is empty.');
    }
    final body = await _fetchText(url);
    dynamic json;
    try {
      json = jsonDecode(body);
    } on FormatException {
      throw UpdateException('The update manifest is not valid JSON.');
    }
    return parseReleases(json);
  }

  Future<AvailableUpdate?> check({
    required String manifestUrl,
    required String currentVersion,
    String? abi,
  }) async {
    final releases = await fetchReleases(manifestUrl: manifestUrl);
    return buildAvailableUpdate(
      currentVersion: currentVersion,
      abi: abi ?? currentAbiName(),
      releases: releases,
    );
  }

  Future<UpdateAsset> resolveChecksum(AvailableUpdate update) async {
    final asset = update.asset;
    if (asset == null) {
      throw UpdateException('No APK is available for this device.');
    }
    final existing = asset.sha256;
    if (existing != null && _isSha256(existing)) return asset;

    final checksumAsset = update.checksumAsset;
    if (checksumAsset == null) {
      throw UpdateException(
        'The release has no SHA-256 checksum. Installation is blocked.',
      );
    }
    final text = await _fetchText(checksumAsset.url);
    final checksum = _findChecksum(text, asset.name);
    if (checksum == null) {
      throw UpdateException('No SHA-256 checksum found for ${asset.name}.');
    }
    return asset.withSha256(checksum);
  }

  Future<File> download(
    UpdateAsset asset, {
    String? version,
    void Function(int received, int? total)? onProgress,
    Directory? targetDirectory,
  }) async {
    final expected = asset.sha256;
    if (expected == null || !_isSha256(expected)) {
      throw UpdateException('The update has no valid SHA-256 checksum.');
    }
    final directory = targetDirectory ??
        Directory(
          '${(await getTemporaryDirectory()).path}${Platform.pathSeparator}updates',
        );
    await directory.create(recursive: true);
    final file = File(
      '${directory.path}${Platform.pathSeparator}${_cacheFileName(asset, version)}',
    );

    // Keep only one cached update: the one requested now.
    await _removeOtherCachedUpdates(directory, keep: file);

    // A completed download survives closing the dialog or postponing install.
    if (await _isValidCachedUpdate(file, asset, expected)) {
      final size = await file.length();
      onProgress?.call(size, asset.size ?? size);
      return file;
    }
    if (await file.exists()) {
      await file.delete();
    }

    final partial = File('${file.path}.part');
    if (await partial.exists()) {
      await partial.delete();
    }

    final client = _client ?? HttpClient();
    client.connectionTimeout = const Duration(seconds: 20);
    try {
      final request = await client.getUrl(Uri.parse(asset.url));
      request.headers.set(
        HttpHeaders.userAgentHeader,
        'StickerAtelier-Updater',
      );
      request.headers.set(HttpHeaders.acceptHeader, 'application/octet-stream');
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        throw UpdateException(
          'Download failed with HTTP ${response.statusCode}.',
        );
      }
      final total =
          response.contentLength > 0 ? response.contentLength : asset.size;
      final sink = partial.openWrite();
      var received = 0;
      try {
        await for (final chunk in response) {
          sink.add(chunk);
          received += chunk.length;
          onProgress?.call(received, total);
        }
      } finally {
        await sink.close();
      }

      final actualSize = await partial.length();
      if (asset.size != null && actualSize != asset.size) {
        await partial.delete();
        throw UpdateException(
          'Downloaded file has the wrong size ($actualSize bytes).',
        );
      }
      final digest = sha256.convert(await partial.readAsBytes()).toString();
      if (digest != expected.toLowerCase()) {
        await partial.delete();
        throw UpdateException('Downloaded file failed SHA-256 verification.');
      }
      await partial.rename(file.path);
      return file;
    } finally {
      if (identical(client, _client)) {
        // Reused client: do not close it here.
      } else {
        client.close(force: true);
      }
    }
  }

  static String _cacheFileName(UpdateAsset asset, String? version) {
    final raw = 'update_${version ?? 'latest'}_${asset.name}';
    final safe = raw.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    return safe.toLowerCase().endsWith('.apk') ? safe : '$safe.apk';
  }

  static Future<bool> _isValidCachedUpdate(
    File file,
    UpdateAsset asset,
    String expected,
  ) async {
    if (!await file.exists()) return false;
    if (asset.size != null && await file.length() != asset.size) return false;
    final digest = sha256.convert(await file.readAsBytes()).toString();
    return digest == expected.toLowerCase();
  }

  static Future<void> _removeOtherCachedUpdates(
    Directory directory, {
    required File keep,
  }) async {
    try {
      await for (final entity in directory.list()) {
        if (entity is! File || entity.path == keep.path) continue;
        final name = entity.path.toLowerCase();
        if (!name.endsWith('.apk') && !name.endsWith('.part')) continue;
        try {
          await entity.delete();
        } on FileSystemException {
          // A previous installer may still hold the file.
        }
      }
    } on FileSystemException {
      // Best-effort cleanup.
    }
  }

  Future<bool> canInstallPackages() async {
    if (!Platform.isAndroid) return false;
    return await _channel.invokeMethod<bool>('canInstallPackages') ?? false;
  }

  Future<void> openInstallSettings() async {
    await _channel.invokeMethod<void>('openInstallSettings');
  }

  Future<void> installApk(File file) async {
    await _channel.invokeMethod<void>('installApk', {'path': file.path});
  }

  Future<String> _fetchText(String url) async {
    final client = _client ?? HttpClient();
    client.connectionTimeout = const Duration(seconds: 20);
    try {
      final request = await client.getUrl(Uri.parse(url));
      request.headers.set(
        HttpHeaders.userAgentHeader,
        'StickerAtelier-Updater',
      );
      request.headers.set(
        HttpHeaders.acceptHeader,
        'application/vnd.github+json, application/json, text/plain',
      );
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        throw UpdateException('HTTP ${response.statusCode} for $url');
      }
      return response.transform(utf8.decoder).join();
    } on SocketException catch (error) {
      throw UpdateException('Network error: ${error.message}');
    } on HandshakeException catch (error) {
      throw UpdateException('TLS error: ${error.message}');
    } finally {
      if (!identical(client, _client)) {
        client.close();
      }
    }
  }

  static bool _isSha256(String value) =>
      RegExp(r'^[a-f0-9]{64}$', caseSensitive: false).hasMatch(value);

  static String? _findChecksum(String text, String fileName) {
    final target = fileName.toLowerCase();
    for (final line in const LineSplitter().convert(text)) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      final parts = trimmed.split(RegExp(r'\s+'));
      if (parts.length < 2) continue;
      final hash = parts.first.toLowerCase();
      if (!_isSha256(hash)) continue;
      final name = parts.last.replaceFirst(RegExp(r'^\*'), '').toLowerCase();
      if (name == target || name.endsWith('/$target')) return hash;
    }
    return null;
  }
}
