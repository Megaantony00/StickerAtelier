enum StickerKind { static, animated }

class StickerInfo {
  const StickerInfo({
    required this.fileName,
    required this.byteLength,
    required this.width,
    required this.height,
    required this.kind,
    required this.emojis,
    this.accessibilityText,
  });

  final String fileName;
  final int byteLength;
  final int width;
  final int height;
  final StickerKind kind;
  final List<String> emojis;
  final String? accessibilityText;

  bool get isAnimated => kind == StickerKind.animated;
}

class TrayInfo {
  const TrayInfo({
    required this.fileName,
    required this.byteLength,
    required this.width,
    required this.height,
    this.animated = false,
  });

  final String fileName;
  final int byteLength;
  final int width;
  final int height;
  final bool animated;
}

class PackInfo {
  const PackInfo({
    required this.identifier,
    required this.title,
    required this.author,
    required this.imageDataVersion,
    required this.animated,
    required this.stickers,
    this.trayIcon,
    this.publisherWebsite,
    this.privacyPolicyWebsite,
    this.licenseAgreementWebsite,
  });

  final String identifier;
  final String title;
  final String author;
  final String imageDataVersion;
  final bool animated;
  final List<StickerInfo> stickers;
  final TrayInfo? trayIcon;
  final String? publisherWebsite;
  final String? privacyPolicyWebsite;
  final String? licenseAgreementWebsite;
}
