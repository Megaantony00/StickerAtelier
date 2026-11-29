enum WhatsAppErrorKind {
  rejectedPack,
  providerUnavailable,
  unknown,
}

WhatsAppErrorKind classifyWhatsAppError(String? message) {
  final text = (message ?? '').toLowerCase();
  if (text.contains('provider') ||
      text.contains('authority') ||
      text.contains('contentprovider')) {
    return WhatsAppErrorKind.providerUnavailable;
  }
  if (text.contains('handlestickerpackpreviewresult') ||
      text.contains('validation_error') ||
      text.contains('validation failed') ||
      text.contains('invalid pack')) {
    return WhatsAppErrorKind.rejectedPack;
  }
  return WhatsAppErrorKind.unknown;
}
