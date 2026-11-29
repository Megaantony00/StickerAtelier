import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:stickers/src/constants.dart';
import 'package:stickers/src/data/whatsapp_stickers_importer.dart';
import 'package:stickers/src/globals.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('sticker_atelier_test_');
    packsDir = '${tempDir.path}/packs';
    mediaCacheDir = '${tempDir.path}/media';
    cacheDir = '${tempDir.path}/cache';
    packs = [];
  });

  tearDown(() async {
    for (var attempt = 0; attempt < 5; attempt++) {
      try {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
        return;
      } on FileSystemException {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
  });

  Future<File> copyFixture(String fixture, String name) async {
    final file = File('${tempDir.path}/$name');
    await file.writeAsBytes(
      await File('test/fixtures/$fixture').readAsBytes(),
    );
    return file;
  }

  test('imports static WhatsApp stickers into one pack with a tray', () async {
    final files = <File>[
      await copyFixture('static.webp', 'sticker_0.webp'),
      await copyFixture('static.webp', 'sticker_1.webp'),
      await copyFixture('static.webp', 'sticker_2.webp'),
    ];

    final result = await importWhatsAppStickerFiles(
      files,
      staticName: 'Demo static',
      animatedName: 'Demo animated',
    );

    expect(result.skipped, 0);
    expect(result.packs, hasLength(1));
    final pack = result.packs.single;
    expect(pack.animated, isFalse);
    expect(pack.stickers, hasLength(3));
    expect(pack.trayIcon, isNotNull);
    expect(await File(pack.trayIcon!).exists(), isTrue);

    final tray = img.decodePng(await File(pack.trayIcon!).readAsBytes());
    expect(tray, isNotNull);
    expect(tray!.width, 96);
    expect(tray.height, 96);
    expect(await File('$packsDir/packs.json').exists(), isTrue);
  });

  test('splits static and animated stickers into separate packs', () async {
    final files = <File>[
      await copyFixture('static.webp', 'static_0.webp'),
      await copyFixture('static.webp', 'static_1.webp'),
      await copyFixture('static.webp', 'static_2.webp'),
      await copyFixture('animated.webp', 'animated_0.webp'),
      await copyFixture('animated.webp', 'animated_1.webp'),
      await copyFixture('animated.webp', 'animated_2.webp'),
    ];

    final result = await importWhatsAppStickerFiles(
      files,
      staticName: 'Demo static',
      animatedName: 'Demo animated',
    );

    expect(result.skipped, 0);
    expect(result.packs, hasLength(2));
    expect(result.packs.where((pack) => pack.animated), hasLength(1));
    expect(result.packs.where((pack) => !pack.animated), hasLength(1));
    for (final pack in result.packs) {
      expect(pack.stickers, hasLength(3));
      expect(pack.trayIcon, isNotNull);
    }
  });

  test('splits more than 30 stickers into balanced packs', () async {
    final files = <File>[];
    for (var i = 0; i < 31; i++) {
      files.add(await copyFixture('static.webp', 'many_$i.webp'));
    }

    final result = await importWhatsAppStickerFiles(files,
        staticName: 'Demo static', animatedName: 'Demo animated');

    expect(result.skipped, 0);
    expect(result.packs, hasLength(2));
    expect(
      result.packs.map((pack) => pack.stickers.length).toSet(),
      {15, 16},
    );
  });

  test('imports a .enc archive of webp stickers', () async {
    final bytes = await File('test/fixtures/static.webp').readAsBytes();
    final archive = Archive();
    for (var i = 0; i < 3; i++) {
      archive.addFile(ArchiveFile('0${i}_sticker.webp', bytes.length, bytes));
    }
    final encFile = File(
      '${tempDir.path}/sticker_123456_STK_PK-TEST-WA0001.enc',
    );
    await encFile.writeAsBytes(ZipEncoder().encode(archive), flush: true);

    await importAnyPack(encFile);

    expect(packs, hasLength(1));
    final pack = packs.single;
    expect(pack.title, 'STK_PK-TEST-WA0001');
    expect(pack.stickers, hasLength(3));
    expect(pack.animated, isFalse);
    expect(pack.trayIcon, isNotNull);
  });

  test('uses the localized animated suffix for archive titles', () async {
    final bytes = await File('test/fixtures/animated.webp').readAsBytes();
    final archive = Archive();
    for (var i = 0; i < 3; i++) {
      archive.addFile(ArchiveFile('0${i}_anim.webp', bytes.length, bytes));
    }
    final encFile = File('${tempDir.path}/STK_PK-TEST-WA0002.enc');
    await encFile.writeAsBytes(ZipEncoder().encode(archive), flush: true);

    await importAnyPack(encFile, animatedSuffix: 'Animato');

    expect(packs, hasLength(1));
    expect(packs.single.title, 'STK_PK-TEST-WA0002 Animato');
    expect(packs.single.animated, isTrue);
  });

  test('skips invalid files and requires at least three valid stickers',
      () async {
    final files = <File>[
      await copyFixture('static.webp', 'valid_0.webp'),
      await copyFixture('static.webp', 'valid_1.webp'),
    ];
    final invalid = File('${tempDir.path}/invalid.webp');
    await invalid.writeAsString('not a webp');
    files.add(invalid);

    await expectLater(
      importWhatsAppStickerFiles(files,
          staticName: 'Demo static', animatedName: 'Demo animated'),
      throwsA(isA<WhatsAppStickersImportException>()),
    );
  });

  test('rejects stickers that are not 512x512', () async {
    final files = <File>[
      await copyFixture('small.webp', 'small_0.webp'),
      await copyFixture('small.webp', 'small_1.webp'),
      await copyFixture('small.webp', 'small_2.webp'),
    ];

    await expectLater(
      importWhatsAppStickerFiles(files,
          staticName: 'Demo static', animatedName: 'Demo animated'),
      throwsA(isA<WhatsAppStickersImportException>()),
    );
  });
}
