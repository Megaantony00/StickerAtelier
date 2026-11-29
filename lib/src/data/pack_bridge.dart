import 'dart:io';
import 'dart:typed_data';

import 'package:pack_core/pack_core.dart';
import 'package:stickers/src/data/sticker.dart';
import 'package:stickers/src/data/sticker_pack.dart';
import 'package:stickers/src/data/tray_generator.dart';

const PackArchiveCodec _codec = PackArchiveCodec();

Future<PackArchive> archiveFromStickerPack(StickerPack pack) async {
  if (pack.stickers.isEmpty) {
    throw PackArchiveException('The pack has no stickers.');
  }

  final assets = <String, Uint8List>{};
  final stickers = <StickerInfo>[];
  for (var i = 0; i < pack.stickers.length; i++) {
    final sticker = pack.stickers[i];
    final file = File(sticker.source);
    if (!await file.exists()) {
      throw PackArchiveException('Missing sticker file: ${sticker.source}');
    }
    final bytes = await file.readAsBytes();
    final WebpInfo webp;
    try {
      webp = probeWebp(bytes);
    } on WebpFormatException catch (error) {
      throw PackArchiveException(
        'Invalid sticker ${sticker.source}: ${error.message}',
      );
    }
    final fileName = 'sticker_$i.webp';
    assets[fileName] = bytes;
    stickers.add(
      StickerInfo(
        fileName: fileName,
        byteLength: bytes.length,
        width: webp.width,
        height: webp.height,
        kind: webp.animated ? StickerKind.animated : StickerKind.static,
        emojis: sticker.emojis,
      ),
    );
  }

  TrayInfo? tray;
  final trayPath = pack.trayIcon;
  if (trayPath != null && await File(trayPath).exists()) {
    final bytes = await File(trayPath).readAsBytes();
    final extension = trayPath.toLowerCase().endsWith('.webp')
        ? 'webp'
        : 'png';
    final fileName = 'tray.$extension';
    tray = probeTrayIcon(fileName, bytes);
    assets[fileName] = bytes;
  }
  if (tray == null) {
    final trayBytes = await generateTrayPng(assets.values.first);
    assets['tray.png'] = trayBytes;
    tray = TrayInfo(
      fileName: 'tray.png',
      byteLength: trayBytes.length,
      width: 96,
      height: 96,
    );
  }

  final info = PackInfo(
    identifier: pack.id,
    title: pack.title,
    author: pack.author,
    imageDataVersion: pack.imageDataVersion,
    animated: pack.animated,
    stickers: stickers,
    trayIcon: tray,
    publisherWebsite: pack.publisherWebsite,
    privacyPolicyWebsite: pack.privacyPolicyWebsite,
    licenseAgreementWebsite: pack.licenseAgreementWebsite,
  );
  _validate(info);
  return PackArchive(info: info, assets: assets);
}

Future<StickerPack> stickerPackFromArchive(
  PackArchive archive, {
  required String targetPacksDir,
  required Set<String> existingIds,
}) async {
  var info = archive.info;
  final assets = Map<String, Uint8List>.from(archive.assets);

  if (info.trayIcon == null || !assets.containsKey(info.trayIcon!.fileName)) {
    final first = info.stickers.first;
    final stickerBytes = assets[first.fileName];
    if (stickerBytes == null) {
      throw PackArchiveException(
        'Missing sticker asset: ${first.fileName}',
      );
    }
    final trayBytes = await generateTrayPng(stickerBytes);
    assets['tray.png'] = trayBytes;
    info = PackInfo(
      identifier: info.identifier,
      title: info.title,
      author: info.author,
      imageDataVersion: info.imageDataVersion,
      animated: info.animated,
      stickers: info.stickers,
      trayIcon: TrayInfo(
        fileName: 'tray.png',
        byteLength: trayBytes.length,
        width: 96,
        height: 96,
      ),
      publisherWebsite: info.publisherWebsite,
      privacyPolicyWebsite: info.privacyPolicyWebsite,
      licenseAgreementWebsite: info.licenseAgreementWebsite,
    );
  }

  // Static stickers can be resized/re-encoded after import, so their size and
  // dimension errors are fixed by StickerPack.normalizeStaticStickers().
  // Animated stickers and everything else are validated strictly.
  _validate(info, allowFixableStaticIssues: true);

  var id = info.identifier;
  while (existingIds.contains(id)) {
    id = '${id}_';
  }

  final directory = Directory('$targetPacksDir/$id');
  await directory.create(recursive: true);

  final stickers = <Sticker>[];
  for (var i = 0; i < info.stickers.length; i++) {
    final item = info.stickers[i];
    final bytes = assets[item.fileName];
    if (bytes == null) {
      throw PackArchiveException('Missing sticker asset: ${item.fileName}');
    }
    final file = File('${directory.path}/sticker_$i.webp');
    await file.writeAsBytes(bytes, flush: true);
    stickers.add(Sticker(file.path, item.emojis));
  }

  final tray = info.trayIcon!;
  final trayBytes = assets[tray.fileName];
  if (trayBytes == null) {
    throw PackArchiveException('Missing tray asset: ${tray.fileName}');
  }
  final trayExtension = tray.fileName.toLowerCase().endsWith('.webp')
      ? 'webp'
      : 'png';
  final trayFile = File('${directory.path}/tray.$trayExtension');
  await trayFile.writeAsBytes(trayBytes, flush: true);

  return StickerPack(
    info.title,
    info.author,
    id,
    stickers,
    info.imageDataVersion,
    info.animated,
    trayIcon: trayFile.path,
    publisherWebsite: info.publisherWebsite,
    privacyPolicyWebsite: info.privacyPolicyWebsite,
    licenseAgreementWebsite: info.licenseAgreementWebsite,
  );
}

void _validate(
  PackInfo info, {
  bool allowFixableStaticIssues = false,
}) {
  final result = PackValidator().validate(info);
  final errors = result.errors.where((issue) {
    if (!allowFixableStaticIssues) return true;
    final index = issue.stickerIndex;
    if (index == null) return true;
    final sticker = info.stickers[index];
    if (sticker.isAnimated) return true;
    return issue.code != 'sticker.dimensions' &&
        issue.code != 'sticker.tooLarge';
  }).toList();
  if (errors.isEmpty) return;
  final messages = errors.map((issue) => issue.message).join(' ');
  throw PackArchiveException('Invalid pack: $messages');
}

PackArchiveCodec get packArchiveCodec => _codec;
