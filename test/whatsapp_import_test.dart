import 'dart:io';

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
    packs = [];
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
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
