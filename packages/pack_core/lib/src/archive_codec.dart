import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import 'models.dart';
import 'webp.dart';

enum PackArchiveFormat { wastickers, appZip }

class PackArchive {
  const PackArchive({required this.info, required this.assets});

  final PackInfo info;
  final Map<String, Uint8List> assets;
}

class PackArchiveException implements Exception {
  PackArchiveException(this.message);

  final String message;

  @override
  String toString() => 'PackArchiveException: $message';
}

TrayInfo probeTrayIcon(String fileName, Uint8List bytes) {
  return PackArchiveCodec._trayInfo(fileName, bytes);
}

class PackArchiveCodec {
  const PackArchiveCodec();

  PackArchive decode(Uint8List bytes, {String? identifier}) {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } on Exception catch (error) {
      throw PackArchiveException('Invalid ZIP: $error');
    }

    final files = <String, Uint8List>{};
    for (final file in archive.files) {
      if (!file.isFile) continue;
      final name = _safeName(file.name);
      if (name.isEmpty) continue;
      files[name] = Uint8List.fromList(file.content);
    }

    if (files.containsKey('pack.json')) {
      return _decodeAppZip(files);
    }
    if (files.containsKey('title.txt') && files.containsKey('author.txt')) {
      return _decodeWastickers(files, identifier: identifier);
    }
    throw PackArchiveException(
      'Unknown pack format: expected pack.json or title.txt/author.txt.',
    );
  }

  Uint8List encode(
    PackArchive pack, {
    PackArchiveFormat format = PackArchiveFormat.appZip,
  }) {
    final archive = Archive();
    switch (format) {
      case PackArchiveFormat.wastickers:
        if (pack.info.animated) {
          throw PackArchiveException(
            'Animated packs must use the app ZIP format.',
          );
        }
        _addText(archive, 'title.txt', pack.info.title);
        _addText(archive, 'author.txt', pack.info.author);
        for (final entry in pack.assets.entries) {
          _addFile(archive, entry.key, entry.value);
        }
        break;
      case PackArchiveFormat.appZip:
        final manifest = <String, Object?>{
          'id': pack.info.identifier,
          'title': pack.info.title,
          'author': pack.info.author,
          'imageDataVersion': pack.info.imageDataVersion,
          'animated': pack.info.animated,
          'stickers': [
            for (final sticker in pack.info.stickers)
              {
                'source': sticker.fileName,
                'emojis': sticker.emojis,
                if (sticker.accessibilityText != null)
                  'accessibilityText': sticker.accessibilityText,
              },
          ],
          'trayIcon': pack.info.trayIcon?.fileName,
          'publisherWebsite': pack.info.publisherWebsite,
          'privacyPolicyWebsite': pack.info.privacyPolicyWebsite,
          'licenseAgreementWebsite': pack.info.licenseAgreementWebsite,
        };
        _addText(archive, 'pack.json', jsonEncode(manifest));
        for (final entry in pack.assets.entries) {
          _addFile(archive, entry.key, entry.value);
        }
        break;
    }
    final encoded = ZipEncoder().encode(archive);
    return Uint8List.fromList(encoded);
  }

  PackArchive _decodeWastickers(
    Map<String, Uint8List> files, {
    String? identifier,
  }) {
    final title = _readText(files['title.txt']).trim();
    final author = _readText(files['author.txt']).trim();
    final stickerFiles = <String, Uint8List>{};
    String? trayName;
    TrayInfo? tray;
    final used = <String>{};

    for (final entry in files.entries) {
      if (entry.key == 'title.txt' || entry.key == 'author.txt') continue;
      final lower = entry.key.toLowerCase();
      if (lower.endsWith('.webp')) {
        stickerFiles[entry.key] = entry.value;
        used.add(entry.key);
        continue;
      }
      if (trayName == null &&
          (lower.endsWith('.png') || lower.endsWith('.webp'))) {
        trayName = entry.key;
        tray = _trayInfo(entry.key, entry.value);
      }
    }

    final stickers = <StickerInfo>[];
    for (final entry in stickerFiles.entries) {
      final webp = _probe(entry.key, entry.value);
      stickers.add(
        StickerInfo(
          fileName: entry.key,
          byteLength: entry.value.length,
          width: webp.width,
          height: webp.height,
          kind: webp.animated ? StickerKind.animated : StickerKind.static,
          emojis: const ['❤'],
        ),
      );
    }
    stickers.sort((a, b) => a.fileName.compareTo(b.fileName));

    final animated = stickers.isNotEmpty &&
        stickers.every((sticker) => sticker.isAnimated);
    if (trayName != null) {
      used.add(trayName);
    }
    return PackArchive(
      info: PackInfo(
        identifier: identifier ?? _identifier(title, author),
        title: title,
        author: author,
        imageDataVersion: '1',
        animated: animated,
        stickers: stickers,
        trayIcon: tray,
      ),
      assets: {
        for (final entry in files.entries)
          if (used.contains(entry.key)) entry.key: entry.value,
      },
    );
  }

  PackArchive _decodeAppZip(Map<String, Uint8List> files) {
    final raw = _readText(files['pack.json']);
    final Map<String, dynamic> json;
    try {
      json = jsonDecode(raw) as Map<String, dynamic>;
    } on Object catch (error) {
      throw PackArchiveException('Invalid pack.json: $error');
    }

    final rawStickers = json['stickers'];
    if (rawStickers is! List) {
      throw PackArchiveException('pack.json has no stickers list.');
    }

    final stickers = <StickerInfo>[];
    for (final item in rawStickers) {
      if (item is! Map) {
        throw PackArchiveException('Invalid sticker entry.');
      }
      final fileName = _safeName(item['source'] as String? ?? '');
      final data = files[fileName];
      if (data == null) {
        throw PackArchiveException('Missing sticker asset: $fileName');
      }
      final webp = _probe(fileName, data);
      final emojis = (item['emojis'] as List? ?? const ['❤'])
          .map((value) => value.toString())
          .toList();
      stickers.add(
        StickerInfo(
          fileName: fileName,
          byteLength: data.length,
          width: webp.width,
          height: webp.height,
          kind: webp.animated ? StickerKind.animated : StickerKind.static,
          emojis: emojis,
          accessibilityText: item['accessibilityText'] as String?,
        ),
      );
    }

    final trayName = json['trayIcon'] as String?;
    final trayData = trayName == null ? null : files[_safeName(trayName)];
    final tray = trayData == null
        ? null
        : _trayInfo(_safeName(trayName!), trayData);

    return PackArchive(
      info: PackInfo(
        identifier: json['id'] as String? ?? _identifier(
          json['title'] as String? ?? '',
          json['author'] as String? ?? '',
        ),
        title: json['title'] as String? ?? '',
        author: json['author'] as String? ?? '',
        imageDataVersion: json['imageDataVersion'] as String? ?? '1',
        animated: json['animated'] as bool? ?? false,
        stickers: stickers,
        trayIcon: tray,
        publisherWebsite: json['publisherWebsite'] as String?,
        privacyPolicyWebsite: json['privacyPolicyWebsite'] as String?,
        licenseAgreementWebsite: json['licenseAgreementWebsite'] as String?,
      ),
      assets: {
        for (final entry in files.entries)
          if (entry.key != 'pack.json') entry.key: entry.value,
      },
    );
  }

  static WebpInfo _probe(String name, Uint8List bytes) {
    try {
      return probeWebp(bytes);
    } on WebpFormatException catch (error) {
      throw PackArchiveException('Invalid WebP "$name": ${error.message}');
    }
  }

  static TrayInfo _trayInfo(String fileName, Uint8List bytes) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.webp')) {
      final info = _probe(fileName, bytes);
      return TrayInfo(
        fileName: fileName,
        byteLength: bytes.length,
        width: info.width,
        height: info.height,
        animated: info.animated,
      );
    }
    final size = _pngSize(bytes);
    return TrayInfo(
      fileName: fileName,
      byteLength: bytes.length,
      width: size.$1,
      height: size.$2,
    );
  }

  static (int, int) _pngSize(Uint8List bytes) {
    if (bytes.length < 24 ||
        bytes[0] != 0x89 ||
        bytes[1] != 0x50 ||
        bytes[2] != 0x4e ||
        bytes[3] != 0x47 ||
        String.fromCharCodes(bytes.sublist(12, 16)) != 'IHDR') {
      throw PackArchiveException('Invalid PNG tray icon.');
    }
    final data = ByteData.sublistView(bytes);
    return (
      data.getUint32(16, Endian.big),
      data.getUint32(20, Endian.big),
    );
  }

  static String _readText(Uint8List? bytes) {
    if (bytes == null) {
      throw PackArchiveException('Missing text entry in pack.');
    }
    return utf8.decode(bytes, allowMalformed: true);
  }

  static String _safeName(String name) {
    final normalized = name.replaceAll('\\', '/');
    final base = p.basename(normalized);
    if (base == '.' || base == '..') return '';
    return base;
  }

  static String _identifier(String title, String author) {
    final digest = sha1.convert(utf8.encode('$title\u0000$author')).toString();
    final slug = title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_.\- ]+'), '_')
        .trim()
        .replaceAll(RegExp(r'\s+'), '_');
    final prefix = slug.isEmpty ? 'pack' : slug;
    return '${prefix.substring(0, prefix.length > 80 ? 80 : prefix.length)}_${digest.substring(0, 12)}';
  }

  static void _addText(Archive archive, String name, String value) {
    _addFile(archive, name, Uint8List.fromList(utf8.encode(value)));
  }

  static void _addFile(Archive archive, String name, Uint8List bytes) {
    archive.addFile(ArchiveFile(name, bytes.length, bytes));
  }
}
