import 'dart:typed_data';

import 'package:pack_core/pack_core.dart';
import 'package:test/test.dart';

Uint8List vp8x({
  required int width,
  required int height,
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

void main() {
  group('probeWebp', () {
    test('reads static VP8X dimensions', () {
      final info = probeWebp(vp8x(width: 512, height: 512));
      expect(info.width, 512);
      expect(info.height, 512);
      expect(info.animated, isFalse);
      expect(info.format, WebpFormat.vp8x);
    });

    test('reads animated VP8X dimensions', () {
      final info = probeWebp(vp8x(width: 512, height: 512, animated: true));
      expect(info.width, 512);
      expect(info.height, 512);
      expect(info.animated, isTrue);
    });

    test('rejects non-WebP data', () {
      expect(
        () => probeWebp(Uint8List.fromList(List<int>.filled(30, 0))),
        throwsA(isA<WebpFormatException>()),
      );
    });

    test('rejects truncated data', () {
      expect(
        () => probeWebp(Uint8List.fromList(List<int>.filled(10, 0))),
        throwsA(isA<WebpFormatException>()),
      );
    });
  });
}
