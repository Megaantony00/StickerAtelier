import 'models.dart';

enum IssueSeverity { error, warning }

class PackIssue {
  const PackIssue({
    required this.code,
    required this.message,
    this.severity = IssueSeverity.error,
    this.stickerIndex,
  });

  final String code;
  final String message;
  final IssueSeverity severity;
  final int? stickerIndex;
}

class ValidationResult {
  const ValidationResult(this.issues);

  final List<PackIssue> issues;

  bool get isValid =>
      issues.every((issue) => issue.severity != IssueSeverity.error);

  List<PackIssue> get errors =>
      issues.where((issue) => issue.severity == IssueSeverity.error).toList();
}

class PackValidator {
  static const int minStickers = 3;
  static const int maxStickers = 30;
  static const int stickerSize = 512;
  static const int maxStaticBytes = 100 * 1024;
  static const int maxAnimatedBytes = 500 * 1024;
  static const int traySize = 96;
  static const int maxTrayBytes = 50 * 1024;
  static const int maxEmojis = 3;
  static const int maxStaticAccessibility = 125;
  static const int maxAnimatedAccessibility = 255;

  static final RegExp _identifierPattern = RegExp(r'^[A-Za-z0-9_.\- ]+$');

  ValidationResult validate(PackInfo pack) {
    final issues = <PackIssue>[];

    void error(String code, String message, {int? stickerIndex}) {
      issues.add(
        PackIssue(
          code: code,
          message: message,
          stickerIndex: stickerIndex,
        ),
      );
    }

    if (pack.identifier.isEmpty ||
        pack.identifier.length > 128 ||
        !_identifierPattern.hasMatch(pack.identifier)) {
      error(
        'pack.identifier',
        'Identifier must be 1-128 chars: letters, digits, space, _, -, .',
      );
    }
    if (pack.title.isEmpty || pack.title.length > 128) {
      error('pack.title', 'Title must be 1-128 characters.');
    }
    if (pack.author.isEmpty || pack.author.length > 128) {
      error('pack.author', 'Author must be 1-128 characters.');
    }
    if (pack.imageDataVersion.isEmpty) {
      error('pack.imageDataVersion', 'imageDataVersion must not be empty.');
    }
    if (pack.stickers.length < minStickers) {
      error(
        'pack.tooFewStickers',
        'A pack needs at least $minStickers stickers.',
      );
    }
    if (pack.stickers.length > maxStickers) {
      error(
        'pack.tooManyStickers',
        'A pack can contain at most $maxStickers stickers.',
      );
    }

    final names = <String>{};
    final kinds = <StickerKind>{};

    for (var i = 0; i < pack.stickers.length; i++) {
      final sticker = pack.stickers[i];
      if (sticker.fileName.isEmpty ||
          sticker.fileName.contains('/') ||
          sticker.fileName.contains('\\')) {
        error(
          'sticker.fileName',
          'Sticker file name must be a plain file name.',
          stickerIndex: i,
        );
      }
      if (!names.add(sticker.fileName)) {
        error(
          'sticker.duplicateFileName',
          'Duplicate sticker file name: ${sticker.fileName}',
          stickerIndex: i,
        );
      }

      kinds.add(sticker.kind);
      if (sticker.width != stickerSize || sticker.height != stickerSize) {
        error(
          'sticker.dimensions',
          'Sticker must be ${stickerSize}x$stickerSize.',
          stickerIndex: i,
        );
      }
      final maxBytes = sticker.isAnimated
          ? maxAnimatedBytes
          : maxStaticBytes;
      if (sticker.byteLength > maxBytes) {
        error(
          'sticker.tooLarge',
          'Sticker exceeds ${maxBytes ~/ 1024} KB.',
          stickerIndex: i,
        );
      }
      if (sticker.emojis.isEmpty || sticker.emojis.length > maxEmojis) {
        error(
          'sticker.emojis',
          'Each sticker needs 1-$maxEmojis emojis.',
          stickerIndex: i,
        );
      }
      final text = sticker.accessibilityText;
      final maxText = sticker.isAnimated
          ? maxAnimatedAccessibility
          : maxStaticAccessibility;
      if (text != null && text.length > maxText) {
        error(
          'sticker.accessibilityText',
          'Accessibility text exceeds $maxText characters.',
          stickerIndex: i,
        );
      }
    }

    if (kinds.length > 1) {
      error('pack.mixedKinds', 'A pack cannot mix static and animated stickers.');
    }
    for (var i = 0; i < pack.stickers.length; i++) {
      if (pack.stickers[i].isAnimated != pack.animated) {
        error(
          'pack.animatedMismatch',
          'Pack type does not match sticker type.',
          stickerIndex: i,
        );
      }
    }

    final tray = pack.trayIcon;
    if (tray == null) {
      error('pack.trayMissing', 'A tray icon is required.');
    } else {
      if (tray.width != traySize || tray.height != traySize) {
        error('pack.trayDimensions', 'Tray icon must be ${traySize}x$traySize.');
      }
      if (tray.byteLength > maxTrayBytes) {
        error('pack.trayTooLarge', 'Tray icon exceeds 50 KB.');
      }
      if (tray.animated) {
        error('pack.trayAnimated', 'Tray icon must be static.');
      }
      if (tray.fileName.isEmpty ||
          tray.fileName.contains('/') ||
          tray.fileName.contains('\\')) {
        error('pack.trayFileName', 'Tray file name must be a plain file name.');
      }
    }

    return ValidationResult(List.unmodifiable(issues));
  }
}
