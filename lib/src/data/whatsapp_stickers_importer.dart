import 'dart:io';
import 'dart:typed_data';

import 'package:pack_core/pack_core.dart';
import 'package:stickers/src/constants.dart';
import 'package:stickers/src/data/load_store.dart';
import 'package:stickers/src/data/sticker.dart';
import 'package:stickers/src/data/sticker_pack.dart';
import 'package:stickers/src/data/tray_generator.dart';
import 'package:stickers/src/globals.dart';

class WhatsAppStickersImportException implements Exception {
  WhatsAppStickersImportException(this.message);

  final String message;

  @override
  String toString() => message;
}

class WhatsAppStickersImportResult {
  const WhatsAppStickersImportResult({
    required this.packs,
    required this.skipped,
  });

  final List<StickerPack> packs;
  final int skipped;
}

Future<WhatsAppStickersImportResult> importWhatsAppStickerFiles(
  List<File> files, {
  String staticName = 'WhatsApp import static',
  String animatedName = 'WhatsApp import animated',
}) async {
  final staticFiles = <File>[];
  final animatedFiles = <File>[];
  var skipped = 0;

  for (final file in files) {
    final bytes = await file.readAsBytes();
    try {
      final info = probeWebp(Uint8List.fromList(bytes));
      if (info.width != PackValidator.stickerSize ||
          info.height != PackValidator.stickerSize) {
        skipped++;
        continue;
      }
      if (info.animated) {
        animatedFiles.add(file);
      } else {
        staticFiles.add(file);
      }
    } on WebpFormatException {
      skipped++;
    }
  }

  final groups = <({String name, List<File> files, bool animated})>[];
  if (staticFiles.isNotEmpty) {
    groups.add((
      name: staticName,
      files: staticFiles.take(PackValidator.maxStickers).toList(),
      animated: false,
    ));
    skipped += staticFiles.length - groups.last.files.length;
  }
  if (animatedFiles.isNotEmpty) {
    groups.add((
      name: animatedName,
      files: animatedFiles.take(PackValidator.maxStickers).toList(),
      animated: true,
    ));
    skipped += animatedFiles.length - groups.last.files.length;
  }

  final imported = <StickerPack>[];
  for (final group in groups) {
    if (group.files.length < PackValidator.minStickers) {
      skipped += group.files.length;
      continue;
    }

    final id = _uniqueId(
        'whatsapp_${DateTime.now().millisecondsSinceEpoch}_${imported.length}');
    final directory = Directory('$packsDir/$id');
    await directory.create(recursive: true);

    final stickers = <Sticker>[];
    for (var i = 0; i < group.files.length; i++) {
      final destination = File('${directory.path}/sticker_$i.webp');
      await group.files[i].copy(destination.path);
      stickers.add(Sticker(destination.path, const ['❤']));
    }

    final trayBytes = await generateTrayPng(
      await File(stickers.first.source).readAsBytes(),
    );
    final trayFile = File('${directory.path}/tray.png');
    await trayFile.writeAsBytes(trayBytes, flush: true);

    final pack = StickerPack(
      group.name,
      'StickerAtelier',
      id,
      stickers,
      '1',
      group.animated,
      trayIcon: trayFile.path,
    );
    packs.add(pack);
    if (Platform.isAndroid) {
      try {
        await pack.normalizeStaticStickers();
      } catch (_) {
        packs.remove(pack);
        await directory.delete(recursive: true);
        savePacks(packs);
        rethrow;
      }
    }
    imported.add(pack);
  }

  if (imported.isEmpty) {
    throw WhatsAppStickersImportException(
      'At least 3 valid 512x512 stickers are required.',
    );
  }
  savePacks(packs);
  return WhatsAppStickersImportResult(packs: imported, skipped: skipped);
}

String _uniqueId(String base) {
  var id = base;
  while (packs.any((pack) => pack.id == id)) {
    id = '${id}_';
  }
  return id;
}
