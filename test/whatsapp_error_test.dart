import 'package:flutter_test/flutter_test.dart';
import 'package:stickers/src/data/whatsapp_error.dart';

void main() {
  test('classifies WhatsApp pack rejections', () {
    expect(
      classifyWhatsAppError('handleStickerPackPreviewResult/failed'),
      WhatsAppErrorKind.rejectedPack,
    );
    expect(
      classifyWhatsAppError('validation_error: invalid pack'),
      WhatsAppErrorKind.rejectedPack,
    );
  });

  test('classifies provider failures', () {
    expect(
      classifyWhatsAppError('ContentProvider not found'),
      WhatsAppErrorKind.providerUnavailable,
    );
    expect(
      classifyWhatsAppError('unknown authority'),
      WhatsAppErrorKind.providerUnavailable,
    );
  });

  test('keeps unknown messages untouched', () {
    expect(
      classifyWhatsAppError('something else'),
      WhatsAppErrorKind.unknown,
    );
  });
}
