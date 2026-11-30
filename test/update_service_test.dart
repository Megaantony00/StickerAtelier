import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stickers/src/updater/update_models.dart';
import 'package:stickers/src/updater/update_service.dart';

void main() {
  late HttpServer server;
  late Directory tempDir;
  final apkBytes = List<int>.generate(2048, (index) => index % 251);
  final apkHash = sha256.convert(apkBytes).toString();
  var apkRequests = 0;

  setUp(() async {
    apkRequests = 0;
    tempDir = await Directory.systemTemp.createTemp('update_test_');
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final response = request.response;
      switch (request.uri.path) {
        case '/releases':
          response.headers.contentType = ContentType.json;
          response.write(
            jsonEncode({
              'releases': [
                {
                  'version': '0.2.0',
                  'notes': 'Test release',
                  'assets': [
                    {
                      'name': 'app-arm64-v8a-release.apk',
                      'url':
                          'http://127.0.0.1:${server.port}/app-arm64-v8a-release.apk',
                      'size': apkBytes.length,
                    },
                    {
                      'name': 'SHA256SUMS.txt',
                      'url': 'http://127.0.0.1:${server.port}/SHA256SUMS.txt',
                      'size': 100,
                    },
                  ],
                },
              ],
            }),
          );
          break;
        case '/app-arm64-v8a-release.apk':
          apkRequests++;
          response.headers.contentType = ContentType.binary;
          response.add(apkBytes);
          break;
        case '/SHA256SUMS.txt':
          response.headers.contentType = ContentType.text;
          response.write('$apkHash  app-arm64-v8a-release.apk\n');
          break;
        default:
          response.statusCode = HttpStatus.notFound;
      }
      await response.close();
    });
  });

  tearDown(() async {
    await server.close(force: true);
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('checks, resolves a checksum and downloads an update', () async {
    final service = UpdateService();
    final releases = await service.fetchReleases(
      manifestUrl: 'http://127.0.0.1:${server.port}/releases',
    );
    final update = buildAvailableUpdate(
      currentVersion: '0.1.0',
      abi: 'arm64-v8a',
      releases: releases,
    );

    expect(update, isNotNull);
    expect(update!.asset, isNotNull);
    expect(update.asset!.sha256, isNull);

    final verified = await service.resolveChecksum(update);
    expect(verified.sha256, apkHash);

    final file = await service.download(
      verified,
      targetDirectory: Directory('${tempDir.path}/updates'),
    );
    expect(await file.exists(), isTrue);
    expect(await file.readAsBytes(), apkBytes);
  });

  test('reuses a completed download instead of downloading it again', () async {
    final service = UpdateService();
    final asset = UpdateAsset(
      name: 'app-arm64-v8a-release.apk',
      url: 'http://127.0.0.1:${server.port}/app-arm64-v8a-release.apk',
      sha256: apkHash,
      size: apkBytes.length,
    );
    final directory = Directory('${tempDir.path}/updates');

    final first = await service.download(
      asset,
      version: '0.2.0',
      targetDirectory: directory,
    );
    final second = await service.download(
      asset,
      version: '0.2.0',
      targetDirectory: directory,
    );

    expect(second.path, first.path);
    expect(apkRequests, 1);
  });

  test('replaces the cached APK when a newer update is downloaded', () async {
    final service = UpdateService();
    final asset = UpdateAsset(
      name: 'app-arm64-v8a-release.apk',
      url: 'http://127.0.0.1:${server.port}/app-arm64-v8a-release.apk',
      sha256: apkHash,
      size: apkBytes.length,
    );
    final directory = Directory('${tempDir.path}/updates');

    final oldFile = await service.download(
      asset,
      version: '0.1.0',
      targetDirectory: directory,
    );
    final newFile = await service.download(
      asset,
      version: '0.2.0',
      targetDirectory: directory,
    );

    expect(oldFile.path, isNot(newFile.path));
    expect(await oldFile.exists(), isFalse);
    expect(await newFile.exists(), isTrue);
    expect(apkRequests, 2);
  });

  test('redownloads a cached APK that does not match the checksum', () async {
    final service = UpdateService();
    final asset = UpdateAsset(
      name: 'app-arm64-v8a-release.apk',
      url: 'http://127.0.0.1:${server.port}/app-arm64-v8a-release.apk',
      sha256: apkHash,
      size: apkBytes.length,
    );
    final directory = Directory('${tempDir.path}/updates');
    await directory.create(recursive: true);
    final cached = File(
      '${directory.path}/update_0.2.0_app-arm64-v8a-release.apk',
    );
    await cached.writeAsBytes(List<int>.filled(apkBytes.length, 7));

    final file = await service.download(
      asset,
      version: '0.2.0',
      targetDirectory: directory,
    );

    expect(await file.readAsBytes(), apkBytes);
    expect(apkRequests, 1);
  });

  test('rejects a download with a wrong checksum', () async {
    final service = UpdateService();
    final file = File('${tempDir.path}/bad.apk');
    await file.writeAsBytes(apkBytes);
    final asset = UpdateAsset(
      name: 'app-arm64-v8a-release.apk',
      url: 'http://127.0.0.1:${server.port}/app-arm64-v8a-release.apk',
      sha256: '0' * 64,
      size: apkBytes.length,
    );

    await expectLater(
      service.download(
        asset,
        targetDirectory: Directory('${tempDir.path}/updates'),
      ),
      throwsA(isA<UpdateException>()),
    );
  });
}
