import 'dart:typed_data';

enum WebpFormat { vp8, vp8l, vp8x }

class WebpInfo {
  const WebpInfo({
    required this.width,
    required this.height,
    required this.animated,
    required this.format,
    required this.byteLength,
  });

  final int width;
  final int height;
  final bool animated;
  final WebpFormat format;
  final int byteLength;
}

class WebpFormatException implements Exception {
  WebpFormatException(this.message);

  final String message;

  @override
  String toString() => 'WebpFormatException: $message';
}

WebpInfo probeWebp(Uint8List bytes) {
  if (bytes.length < 20) {
    throw WebpFormatException('File too short.');
  }
  if (String.fromCharCodes(bytes.sublist(0, 4)) != 'RIFF' ||
      String.fromCharCodes(bytes.sublist(8, 12)) != 'WEBP') {
    throw WebpFormatException('Not a WebP RIFF container.');
  }

  final fourCC = String.fromCharCodes(bytes.sublist(12, 16));
  final data = ByteData.sublistView(bytes);

  if (fourCC == 'VP8X') {
    if (bytes.length < 30) {
      throw WebpFormatException('Truncated VP8X header.');
    }
    final flags = bytes[20];
    final width = 1 +
        bytes[24] +
        (bytes[25] << 8) +
        (bytes[26] << 16);
    final height = 1 +
        bytes[27] +
        (bytes[28] << 8) +
        (bytes[29] << 16);
    return WebpInfo(
      width: width,
      height: height,
      animated: (flags & 0x02) != 0 || _hasAnimationChunk(bytes, 30),
      format: WebpFormat.vp8x,
      byteLength: bytes.length,
    );
  }

  if (fourCC == 'VP8 ') {
    if (bytes.length < 30) {
      throw WebpFormatException('Truncated VP8 header.');
    }
    final startCode = bytes[23] == 0x9d &&
        bytes[24] == 0x01 &&
        bytes[25] == 0x2a;
    if (!startCode) {
      throw WebpFormatException('VP8 frame start code missing.');
    }
    final width = (data.getUint16(26, Endian.little)) & 0x3fff;
    final height = (data.getUint16(28, Endian.little)) & 0x3fff;
    return WebpInfo(
      width: width,
      height: height,
      animated: false,
      format: WebpFormat.vp8,
      byteLength: bytes.length,
    );
  }

  if (fourCC == 'VP8L') {
    if (bytes.length < 25 || bytes[20] != 0x2f) {
      throw WebpFormatException('Invalid VP8L header.');
    }
    final bits = data.getUint32(21, Endian.little);
    final width = (bits & 0x3fff) + 1;
    final height = ((bits >> 14) & 0x3fff) + 1;
    return WebpInfo(
      width: width,
      height: height,
      animated: false,
      format: WebpFormat.vp8l,
      byteLength: bytes.length,
    );
  }

  throw WebpFormatException('Unsupported WebP chunk: $fourCC');
}

bool _hasAnimationChunk(Uint8List bytes, int start) {
  var offset = start;
  var guard = 0;
  while (offset + 8 <= bytes.length && guard++ < 10000) {
    final fourCC = String.fromCharCodes(bytes.sublist(offset, offset + 4));
    if (fourCC == 'ANIM' || fourCC == 'ANMF') {
      return true;
    }
    final data = ByteData.sublistView(bytes);
    final size = data.getUint32(offset + 4, Endian.little);
    offset += 8 + size + (size.isOdd ? 1 : 0);
  }
  return false;
}
