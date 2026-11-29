/// Geometry helper for fitting a sticker into a square canvas without
/// stretching it.
class StickerFit {
  const StickerFit({
    required this.width,
    required this.height,
    required this.offsetX,
    required this.offsetY,
  });

  final int width;
  final int height;
  final int offsetX;
  final int offsetY;
}

StickerFit fitStickerInSquare(
  int width,
  int height, {
  int size = 512,
}) {
  if (width <= 0 || height <= 0) {
    throw ArgumentError('Sticker dimensions must be positive.');
  }
  if (size <= 0) {
    throw ArgumentError('Canvas size must be positive.');
  }
  final longestSide = width > height ? width : height;
  final factor = size / longestSide;
  final scaledWidth = (width * factor).round().clamp(1, size).toInt();
  final scaledHeight = (height * factor).round().clamp(1, size).toInt();
  return StickerFit(
    width: scaledWidth,
    height: scaledHeight,
    offsetX: (size - scaledWidth) ~/ 2,
    offsetY: (size - scaledHeight) ~/ 2,
  );
}
