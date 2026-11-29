import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Generates a static 96x96 PNG tray icon from the first frame of a sticker.
Future<Uint8List> generateTrayPng(Uint8List stickerBytes) async {
  final decoded = img.decodeImage(stickerBytes);
  if (decoded == null) {
    throw StateError('Could not decode sticker for tray generation.');
  }
  final tray = img.copyResizeCropSquare(decoded, size: 96);
  return Uint8List.fromList(img.encodePng(tray));
}
