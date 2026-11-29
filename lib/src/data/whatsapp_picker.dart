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
