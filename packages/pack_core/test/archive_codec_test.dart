import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:pack_core/pack_core.dart';
import 'package:test/test.dart';

Uint8List vp8x({
  int width = 512,
  int height = 512,
  bool animated = false,
}) {
  final bytes = Uint8List(30);
  final data = ByteData.sublistView(bytes);
  bytes.setRange(0, 4, 'RIFF'.codeUnits);
  data.setUint32(4, 22, Endian.little);
  bytes.setRange(8, 12, 'WEBP'.codeUnits);
  bytes.setRange(12, 16, 'VP8X'.codeUnits);
  data.setUint32(16, 10, Endian.little);
  bytes[20] = animated ? 0x02 : 0;

  final w = width - 1;
  bytes[24] = w & 0xff;
  bytes[25] = (w >> 8) & 0xff;
  bytes[26] = (w >> 16) & 0xff;

  final h = height - 1;
  bytes[27] = h & 0xff;
  bytes[28] = (h >> 8) & 0xff;
  bytes[29] = (h >> 16) & 0xff;
  return bytes;
}

Uint8List trayPng() {
  final bytes = Uint8List(24);
  final data = ByteData.sublistView(bytes);
  bytes.setRange(0, 8, [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
  data.setUint32(8, 13, Endian.big);
  bytes.setRange(12, 16, 'IHDR'.codeUnits);
  data.setUint32(16, 96, Endian.big);
  data.setUint32(20, 96, Endian.big);
  return bytes;
}

Uint8List buildZip(Map<String, List<int>> files) {
  final archive = Archive();
  for (final entry in files.entries) {
    archive.addFile(
      ArchiveFile(entry.key, entry.value.length, entry.value),
    );
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

Uint8List wastickersZip({
  String title = 'Pack',
  String author = 'Author',
  bool animated = false,
  bool leadingSlash = false,
}) {
  final prefix = leadingSlash ? '/' : '';
  return buildZip({
    '${prefix}title.txt': utf8.encode(title),
    '${prefix}author.txt': utf8.encode(author),
    '${prefix}000.webp': vp8x(animated: animated),
    '${prefix}001.webp': vp8x(animated: animated),
    '${prefix}002.webp': vp8x(animated: animated),
    '${prefix}tray.png': trayPng(),
  });
}

Uint8List appZip({
  String id = 'pack_1',
  String title = 'Pack',
  String author = 'Author',
  bool animated = false,
}) {
  final manifest = {
    'id': id,
    'title': title,
    'author': author,
    'imageDataVersion': '7',
    'animated': animated,
    'stickers': [
      {'source': '000.webp', 'emojis': ['😀']},
      {'source': '001.webp', 'emojis': ['😂']},
      {'source': '002.webp', 'emojis': ['❤']},
    ],
    'trayIcon': 'tray.png',
    'publisherWebsite': 'https://example.com',
    'privacyPolicyWebsite': null,
    'licenseAgreementWebsite': null,
  };
  return buildZip({
    'pack.json': utf8.encode(jsonEncode(manifest)),
    '000.webp': vp8x(),
    '001.webp': vp8x(),
    '002.webp': vp8x(),
    'tray.png': trayPng(),
  });
}

void main() {
  const codec = PackArchiveCodec();

  group('wastickers', () {
    test('decodes static pack', () {
      final pack = codec.decode(wastickersZip(title: 'Sborrify'));
      expect(pack.info.title, 'Sborrify');
      expect(pack.info.author, 'Author');
      expect(pack.info.animated, isFalse);
      expect(pack.info.stickers, hasLength(3));
      expect(pack.info.trayIcon?.width, 96);
      expect(pack.info.trayIcon?.height, 96);
      expect(pack.assets, hasLength(4));
      expect(pack.info.identifier, isNotEmpty);
    });

    test('decodes animated pack', () {
      final pack = codec.decode(wastickersZip(animated: true));
      expect(pack.info.animated, isTrue);
      expect(
        pack.info.stickers.every((sticker) => sticker.isAnimated),
        isTrue,
      );
    });

    test('normalizes leading slashes', () {
      final pack = codec.decode(wastickersZip(leadingSlash: true));
      expect(pack.info.stickers.map((sticker) => sticker.fileName),
          containsAll(['000.webp', '001.webp', '002.webp']));
      expect(pack.assets.containsKey('000.webp'), isTrue);
    });

    test('round-trips a static pack', () {
      final decoded = codec.decode(wastickersZip());
      final encoded = codec.encode(
        decoded,
        format: PackArchiveFormat.wastickers,
      );
      final again = codec.decode(encoded);
      expect(again.info.title, decoded.info.title);
      expect(again.info.stickers, hasLength(3));
      expect(again.info.animated, isFalse);
    });

    test('refuses to encode an animated wastickers', () {
      final animated = codec.decode(wastickersZip(animated: true));
      expect(
        () => codec.encode(animated, format: PackArchiveFormat.wastickers),
        throwsA(isA<PackArchiveException>()),
      );
    });
  });

  group('app zip', () {
    test('decodes metadata and emojis', () {
      final pack = codec.decode(appZip(title: 'ADV'));
      expect(pack.info.identifier, 'pack_1');
      expect(pack.info.title, 'ADV');
      expect(pack.info.imageDataVersion, '7');
      expect(pack.info.publisherWebsite, 'https://example.com');
      expect(pack.info.stickers.first.emojis, ['😀']);
      expect(pack.info.trayIcon?.width, 96);
    });

    test('round-trips an app zip', () {
      final decoded = codec.decode(appZip());
      final encoded = codec.encode(decoded);
      final again = codec.decode(encoded);
      expect(again.info.title, decoded.info.title);
      expect(again.info.identifier, decoded.info.identifier);
      expect(again.info.stickers, hasLength(3));
      expect(again.info.stickers.first.emojis, ['😀']);
    });
  });

  test('rejects unknown or corrupt archives', () {
    expect(
      () => codec.decode(Uint8List.fromList([1, 2, 3])),
      throwsA(isA<PackArchiveException>()),
    );
    expect(
      () => codec.decode(buildZip({'random.txt': utf8.encode('x')})),
      throwsA(isA<PackArchiveException>()),
    );
  });
}
