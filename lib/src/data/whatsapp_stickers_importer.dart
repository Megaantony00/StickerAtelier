import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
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
    groups.add((name: staticName, files: staticFiles, animated: false));
  }
  if (animatedFiles.isNotEmpty) {
    groups.add((name: animatedName, files: animatedFiles, animated: true));
  }

  final imported = <StickerPack>[];
  for (final group in groups) {
    final chunks = _splitStickerFiles(group.files);
    if (chunks.isEmpty) {
      skipped += group.files.length;
      continue;
    }
    for (var chunkIndex = 0; chunkIndex < chunks.length; chunkIndex++) {
      final chunk = chunks[chunkIndex];
      final packName =
          chunks.length > 1 ? '${group.name} ${chunkIndex + 1}' : group.name;
      final id = _uniqueId(
          'whatsapp_${DateTime.now().millisecondsSinceEpoch}_${imported.length}');
      final directory = Directory('$packsDir/$id');
      await directory.create(recursive: true);

      final stickers = <Sticker>[];
      for (var i = 0; i < chunk.length; i++) {
        final destination = File('${directory.path}/sticker_$i.webp');
        await chunk[i].copy(destination.path);
        stickers.add(Sticker(destination.path, const ['❤']));
      }

      final trayBytes = await generateTrayPng(
        await File(stickers.first.source).readAsBytes(),
      );
      final trayFile = File('${directory.path}/tray.png');
      await trayFile.writeAsBytes(trayBytes, flush: true);

      final pack = StickerPack(
        packName,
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
  }

  if (imported.isEmpty) {
    throw WhatsAppStickersImportException(
      'At least 3 valid 512x512 stickers are required.',
    );
  }
  savePacks(packs);
  return WhatsAppStickersImportResult(packs: imported, skipped: skipped);
}

/// Imports our app ZIP/manifest packs and falls back to a plain ZIP or `.enc`
/// archive containing 512x512 WebP stickers (the format used by the WhatsApp
/// sticker packs folder).
Future<void> importAnyPack(
  File file, {
  String animatedSuffix = 'animated',
}) async {
  try {
    await importPack(file);
  } on PackArchiveException {
    await importStickerArchive(file, animatedSuffix: animatedSuffix);
  }
}

Future<WhatsAppStickersImportResult> importStickerArchive(
  File file, {
  String? baseName,
  String animatedSuffix = 'animated',
}) async {
  final Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(await file.readAsBytes());
  } on Exception {
    throw WhatsAppStickersImportException('Not a valid sticker ZIP.');
  }

  await Directory(mediaCacheDir).create(recursive: true);
  final tempDir = await Directory(mediaCacheDir).createTemp('sticker_zip_');
  try {
    final entries = archive.files
        .where((entry) =>
            entry.isFile && entry.name.toLowerCase().endsWith('.webp'))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final files = <File>[];
    for (final entry in entries) {
      final content = entry.content;
      final safeName = entry.name
          .split('/')
          .last
          .replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
      final stickerFile = File('${tempDir.path}/${files.length}_$safeName');
      await stickerFile.writeAsBytes(content, flush: true);
      files.add(stickerFile);
    }
    if (files.isEmpty) {
      throw WhatsAppStickersImportException(
        'The archive contains no WebP stickers.',
      );
    }
    final title = baseName ?? _archiveTitle(file);
    return await importWhatsAppStickerFiles(
      files,
      staticName: title,
      animatedName: '$title $animatedSuffix',
    );
  } finally {
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } on FileSystemException {
      // Best-effort cleanup: the imported pack files are already copied.
    }
  }
}

String _archiveTitle(File file) {
  var name = file.uri.pathSegments.last;
  // The native picker copies picked files as sticker_<random>_<name>.
  name = name.replaceFirst(RegExp(r'^sticker_\d+_'), '');
  name = name.replaceFirst(
    RegExp(r'\.(zip|enc)$', caseSensitive: false),
    '',
  );
  return name.isEmpty ? 'WhatsApp import' : name;
}

List<List<File>> _splitStickerFiles(List<File> files) {
  if (files.length < PackValidator.minStickers) return const [];
  if (files.length <= PackValidator.maxStickers) return [files];

  final count = (files.length / PackValidator.maxStickers).ceil();
  final base = files.length ~/ count;
  final remainder = files.length % count;
  final chunks = <List<File>>[];
  var index = 0;
  for (var i = 0; i < count; i++) {
    final size = base + (i < remainder ? 1 : 0);
    chunks.add(files.sublist(index, index + size));
    index += size;
  }
  return chunks;
}

String _uniqueId(String base) {
  var id = base;
  while (packs.any((pack) => pack.id == id)) {
    id = '${id}_';
  }
  return id;
}
