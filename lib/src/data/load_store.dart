import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_archive/flutter_archive.dart';
import 'package:image_editor/image_editor.dart';
import 'package:pack_core/pack_core.dart';
import 'package:share_plus/share_plus.dart';
import 'package:stickers/src/constants.dart';
import 'package:stickers/src/data/pack_bridge.dart';
import 'package:stickers/src/data/sticker.dart';
import 'package:stickers/src/data/sticker_pack.dart';
import 'package:stickers/src/globals.dart';

void savePacks(List<StickerPack> packs) {
  final output = File("$packsDir/packs.json");
  output.parent.createSync(recursive: true);
  output.writeAsStringSync(
    jsonEncode(packs.map((pack) => pack.toJson()).toList()),
  );
}

Future<void> exportPack(StickerPack pack) async {
  Stopwatch sw = Stopwatch()..start();
  final archive = await archiveFromStickerPack(pack);
  final bytes = const PackArchiveCodec().encode(
    archive,
    format: PackArchiveFormat.appZip,
  );
  final safeTitle = pack.title.replaceAll(
    RegExp(r"[^ \-_!&a-zA-Z0-9]"),
    "_",
  );
  final zipFile = File(
    "$exportCacheDir/${safeTitle}_${pack.id}.zip",
  );
  await zipFile.writeAsBytes(bytes, flush: true);

  debugPrint(
    "Exported to: ${zipFile.path} t=${sw.elapsedMilliseconds}ms",
  );
  await SharePlus.instance.share(
    ShareParams(files: [XFile(zipFile.path)]),
  );
}

Future<void> importPack(File f) async {
  final extension = f.path.split('.').last.toLowerCase();
  if (extension == 'stickify') {
    await _importStickify(f);
    return;
  }

  final archive = const PackArchiveCodec().decode(await f.readAsBytes());
  final pack = await stickerPackFromArchive(
    archive,
    targetPacksDir: packsDir,
    existingIds: packs.map((pack) => pack.id).toSet(),
  );
  packs.add(pack);
  try {
    await pack.normalizeStaticStickers();
  } catch (_) {
    packs.remove(pack);
    await Directory('$packsDir/${pack.id}').delete(recursive: true);
    rethrow;
  }
  savePacks(packs);
}

Future<void> _importStickify(File f) async {
  Stopwatch sw = Stopwatch()..start();
  final unzipDir = Directory(
    "$mediaCacheDir/pack_${DateTime.timestamp().millisecondsSinceEpoch}/",
  );
  await unzipDir.create(recursive: true);
  await ZipFile.extractToDirectory(zipFile: f, destinationDir: unzipDir);
  debugPrint("Unzip t=${sw.elapsedMilliseconds}ms");

  final packsToAdd = <StickerPack>[];
  final dirs = unzipDir.listSync().whereType<Directory>();
  for (final dir in dirs) {
    final contentsFile = File('${dir.path}/contents.json');
    if (!await contentsFile.exists()) continue;
    final json = jsonDecode(await contentsFile.readAsString());
    for (final packJson in json['sticker_packs']) {
      final pack = StickerPack(
        packJson['name'],
        packJson['publisher'],
        packJson['identifier'],
        (packJson['stickers'] as List)
            .map(
              (sticker) => Sticker(
                '${dir.path}/${sticker['image_file']}',
                (sticker['emojis'] as List).isEmpty
                    ? ['❤']
                    : (sticker['emojis'] as List)
                        .map((emoji) => emoji.toString())
                        .toList(),
              ),
            )
            .toList(),
        packJson['image_data_version'],
        packJson['animated_sticker_pack'] ?? false,
        publisherWebsite: packJson['publisher_website'],
        licenseAgreementWebsite: packJson['license_agreement_website'],
        privacyPolicyWebsite: packJson['privacy_policy_website'],
      );
      packsToAdd.add(pack);
    }
  }

  for (final pack in packsToAdd) {
    while (packs.any((existing) => existing.id == pack.id)) {
      pack.id = '${pack.id}_';
    }
    await Directory('$packsDir/${pack.id}').create(recursive: true);
    for (var i = 0; i < pack.stickers.length; i++) {
      final destination = File('$packsDir/${pack.id}/imported_$i.webp');
      await File(pack.stickers[i].source).copy(destination.path);
      pack.stickers[i].source = destination.path;
    }
    if (pack.trayIcon != null) {
      final destination = File('$packsDir/${pack.id}/imported_tray.png');
      await File(pack.trayIcon!).copy(destination.path);
      pack.trayIcon = destination.path;
    }
    packs.add(pack);
    try {
      await pack.normalizeStaticStickers();
    } catch (_) {
      packs.remove(pack);
      await Directory('$packsDir/${pack.id}').delete(recursive: true);
      await unzipDir.delete(recursive: true);
      rethrow;
    }
  }

  await unzipDir.delete(recursive: true);
  savePacks(packs);
}

Future<List<StickerPack>> getPacks() async {
  File input = File("$packsDir/packs.json");
  if (await input.exists()) {
    return (jsonDecode(await input.readAsString()) as List)
        .map((json) => StickerPack.fromJson(json))
        .toList();
  }
  return List.empty(growable: true);
}

Future<Uint8List> cropSticker(Rect cropRect, Uint8List rawImageData,
    StickerPack pack, int index, double rotation) async {
  // Apply crop then scale then put on 512x512 transparent image in center

  final crop = ImageEditorOption();
  Size oldSize = cropRect.size;
  crop.addOption(RotateOption(rotation.toInt()));
  crop.addOption(ClipOption.fromRect(cropRect));
  Size newSize;
  // Make the longest border exactly 512 pixels wide, preserving aspect ratio
  if (oldSize.height > oldSize.width) {
    newSize = Size(oldSize.width * 512 / oldSize.height, 512);
  } else {
    newSize = Size(512, oldSize.height * 512 / oldSize.width);
  }
  crop.addOption(
    ScaleOption(
      newSize.width.toInt(),
      newSize.height.toInt(),
    ),
  );
  crop.outputFormat =
      const OutputFormat.png(); // Ensure the format supports transparency
  final intermediate = (await ImageEditor.editImage(
      image: rawImageData, imageEditorOption: crop))!;

  final option = ImageMergeOption(
    canvasSize: const Size.square(512),
    format: const OutputFormat.webp_lossy(50),
  );

  option.addImage(
    MergeImageConfig(
      image: MemoryImageSource(intermediate),
      position: ImagePosition(
        Offset((512 - newSize.width) / 2, (512 - newSize.height) / 2),
        newSize,
      ),
    ),
  );
  return (await ImageMerger.mergeToMemory(option: option))!;
}

/// Adds a sticker to a sticker pack
/// Copies the file to the required place
///
/// If [index] is 30 it changes the tray icon.
void addToPack(StickerPack pack, int index, Uint8List data) {
  Directory("$packsDir/${pack.id}").createSync(recursive: true);
  File output;
  if (index == 30) {
    output = File(
        "$packsDir/${pack.id}/tray_${DateTime.now().millisecondsSinceEpoch}.webp");
    output.writeAsBytesSync(data);
    pack.trayIcon = output.path;
  } else {
    output = File(
        "$packsDir/${pack.id}/sticker_${index}_${DateTime.now().millisecondsSinceEpoch}.webp");
    output.writeAsBytesSync(data);
    pack.stickers.add(Sticker(output.path, ["❤"]));
  }
  pack.onEdit();
  savePacks(packs);
  // Clear media cache after importing a sticker
  print("Clearing media cache");
  Directory(mediaCacheDir).list().listen((entry) => entry.delete());
}

Future<File> saveTemp(Uint8List data) async {
  File output =
      File("$mediaCacheDir/${DateTime.now().millisecondsSinceEpoch}.tmp.webp");
  await output.writeAsBytes(data);
  return output;
}
