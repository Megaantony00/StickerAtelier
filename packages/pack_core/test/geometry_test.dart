import 'package:pack_core/pack_core.dart';
import 'package:test/test.dart';

void main() {
  test('square stickers fill the canvas', () {
    final fit = fitStickerInSquare(512, 512);
    expect(fit.width, 512);
    expect(fit.height, 512);
    expect(fit.offsetX, 0);
    expect(fit.offsetY, 0);
  });

  test('landscape stickers preserve aspect ratio and are centered', () {
    final fit = fitStickerInSquare(1024, 512);
    expect(fit.width, 512);
    expect(fit.height, 256);
    expect(fit.offsetX, 0);
    expect(fit.offsetY, 128);
  });

  test('portrait stickers preserve aspect ratio and are centered', () {
    final fit = fitStickerInSquare(100, 200);
    expect(fit.width, 256);
    expect(fit.height, 512);
    expect(fit.offsetX, 128);
    expect(fit.offsetY, 0);
  });

  test('tiny stickers are scaled up without distortion', () {
    final fit = fitStickerInSquare(1, 1);
    expect(fit.width, 512);
    expect(fit.height, 512);
  });

  test('invalid dimensions are rejected', () {
    expect(() => fitStickerInSquare(0, 10), throwsArgumentError);
    expect(() => fitStickerInSquare(10, 0), throwsArgumentError);
  });
}
