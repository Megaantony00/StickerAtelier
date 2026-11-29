import 'dart:io';

import 'package:flutter/services.dart';

const MethodChannel _channel =
    MethodChannel('de.loicezt.stickers/whatsapp_picker');

/// Opens DocumentsUI directly in the WhatsApp sticker folder.
Future<List<File>> pickWhatsAppStickerFiles() async {
  if (!Platform.isAndroid) return const [];
  final paths = await _channel.invokeListMethod<String>('pickStickers') ??
      const <String>[];
  return paths.map((path) => File(path)).toList();
}

class StickerFolderSelection {
  const StickerFolderSelection(this.name, this.files);

  final String name;
  final List<File> files;
}

/// Lets the user pick a whole folder and returns every WebP sticker inside it.
Future<StickerFolderSelection?> pickWhatsAppStickerFolder() async {
  if (!Platform.isAndroid) return null;
  final result =
      await _channel.invokeMapMethod<String, dynamic>('pickStickerFolder');
  if (result == null) return null;
  final paths = (result['paths'] as List?)?.cast<String>() ?? const <String>[];
  return StickerFolderSelection(
    result['name'] as String? ?? 'WhatsApp import',
    paths.map((path) => File(path)).toList(),
  );
}
