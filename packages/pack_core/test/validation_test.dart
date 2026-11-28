import 'package:pack_core/pack_core.dart';
import 'package:test/test.dart';

StickerInfo sticker({
  String fileName = '001.webp',
  int byteLength = 10 * 1024,
  int width = 512,
  int height = 512,
  StickerKind kind = StickerKind.static,
  List<String> emojis = const ['😀'],
  String? accessibilityText,
}) {
  return StickerInfo(
    fileName: fileName,
    byteLength: byteLength,
    width: width,
    height: height,
    kind: kind,
    emojis: emojis,
    accessibilityText: accessibilityText,
  );
}

List<StickerInfo> stickers(
  int count, {
  StickerKind kind = StickerKind.static,
  int byteLength = 10 * 1024,
}) {
  return List<StickerInfo>.generate(
    count,
    (index) => sticker(
      fileName: '${index.toString().padLeft(3, '0')}.webp',
      byteLength: byteLength,
      kind: kind,
    ),
  );
}

PackInfo pack({
  String identifier = 'pack_1',
  String title = 'Pack',
  String author = 'Author',
  String imageDataVersion = '1',
  bool animated = false,
  List<StickerInfo>? packStickers,
  TrayInfo? tray = const TrayInfo(
    fileName: 'tray.png',
    byteLength: 4 * 1024,
    width: 96,
    height: 96,
  ),
}) {
  return PackInfo(
    identifier: identifier,
    title: title,
    author: author,
    imageDataVersion: imageDataVersion,
    animated: animated,
    stickers: packStickers ?? stickers(3),
    trayIcon: tray,
  );
}

List<String> codes(PackInfo value) {
  return PackValidator()
      .validate(value)
      .issues
      .map((issue) => issue.code)
      .toList();
}

void main() {
  final validator = PackValidator();

  group('valid packs', () {
    test('accepts a static pack', () {
      expect(validator.validate(pack()).isValid, isTrue);
    });

    test('accepts an animated pack at the size limit', () {
      final value = pack(
        animated: true,
        packStickers: stickers(
          3,
          kind: StickerKind.animated,
          byteLength: PackValidator.maxAnimatedBytes,
        ),
      );
      expect(validator.validate(value).isValid, isTrue);
    });

    test('accepts 30 stickers', () {
      expect(validator.validate(pack(packStickers: stickers(30))).isValid, isTrue);
    });
  });

  group('pack limits', () {
    test('rejects fewer than 3 stickers', () {
      expect(codes(pack(packStickers: stickers(2))), contains('pack.tooFewStickers'));
    });

    test('rejects more than 30 stickers', () {
      expect(codes(pack(packStickers: stickers(31))), contains('pack.tooManyStickers'));
    });

    test('rejects mixed static and animated stickers', () {
      final value = pack(
        packStickers: [
          sticker(fileName: '001.webp'),
          sticker(fileName: '002.webp'),
          sticker(fileName: '003.webp', kind: StickerKind.animated),
        ],
      );
      expect(codes(value), contains('pack.mixedKinds'));
      expect(codes(value), contains('pack.animatedMismatch'));
    });

    test('rejects an animated flag that does not match stickers', () {
      expect(
        codes(pack(animated: true)),
        contains('pack.animatedMismatch'),
      );
    });
  });

  group('sticker validation', () {
    test('rejects wrong dimensions', () {
      expect(
        codes(pack(packStickers: stickers(3)..[0] = sticker(width: 511))),
        contains('sticker.dimensions'),
      );
    });

    test('rejects a static sticker over 100 KB', () {
      final value = pack(
        packStickers: [
          sticker(byteLength: PackValidator.maxStaticBytes + 1),
          ...stickers(2),
        ],
      );
      expect(codes(value), contains('sticker.tooLarge'));
    });

    test('rejects an animated sticker over 500 KB', () {
      final value = pack(
        animated: true,
        packStickers: [
          sticker(
            kind: StickerKind.animated,
            byteLength: PackValidator.maxAnimatedBytes + 1,
          ),
          ...stickers(2, kind: StickerKind.animated),
        ],
      );
      expect(codes(value), contains('sticker.tooLarge'));
    });

    test('rejects empty and too many emojis', () {
      expect(
        codes(pack(packStickers: [sticker(emojis: const []), ...stickers(2)])),
        contains('sticker.emojis'),
      );
      expect(
        codes(
          pack(
            packStickers: [
              sticker(emojis: const ['😀', '😁', '😂', '🤣']),
              ...stickers(2),
            ],
          ),
        ),
        contains('sticker.emojis'),
      );
    });

    test('rejects duplicate file names', () {
      final value = pack(
        packStickers: [
          sticker(fileName: '001.webp'),
          sticker(fileName: '001.webp'),
          sticker(fileName: '002.webp'),
        ],
      );
      expect(codes(value), contains('sticker.duplicateFileName'));
    });

    test('rejects oversized accessibility text', () {
      final value = pack(
        packStickers: [
          sticker(accessibilityText: 'a' * 126),
          ...stickers(2),
        ],
      );
      expect(codes(value), contains('sticker.accessibilityText'));
    });
  });

  group('tray validation', () {
    test('rejects missing tray', () {
      expect(codes(pack(tray: null)), contains('pack.trayMissing'));
    });

    test('rejects wrong tray dimensions', () {
      const tray = TrayInfo(
        fileName: 'tray.png',
        byteLength: 4 * 1024,
        width: 95,
        height: 96,
      );
      expect(codes(pack(tray: tray)), contains('pack.trayDimensions'));
    });

    test('rejects an oversized tray', () {
      final tray = TrayInfo(
        fileName: 'tray.png',
        byteLength: PackValidator.maxTrayBytes + 1,
        width: 96,
        height: 96,
      );
      expect(codes(pack(tray: tray)), contains('pack.trayTooLarge'));
    });

    test('rejects an animated tray', () {
      const tray = TrayInfo(
        fileName: 'tray.png',
        byteLength: 4 * 1024,
        width: 96,
        height: 96,
        animated: true,
      );
      expect(codes(pack(tray: tray)), contains('pack.trayAnimated'));
    });
  });

  group('metadata validation', () {
    test('rejects invalid identifiers', () {
      expect(codes(pack(identifier: 'pack/1')), contains('pack.identifier'));
    });

    test('rejects empty title and author', () {
      expect(codes(pack(title: '')), contains('pack.title'));
      expect(codes(pack(author: '')), contains('pack.author'));
    });

    test('rejects empty imageDataVersion', () {
      expect(codes(pack(imageDataVersion: '')), contains('pack.imageDataVersion'));
    });
  });
}
