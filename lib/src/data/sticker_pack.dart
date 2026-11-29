import 'dart:io';
import 'dart:ui' show Offset, Size;

import 'package:flutter/foundation.dart';
import 'package:image_editor/image_editor.dart';
import 'package:pack_core/pack_core.dart';
import 'package:stickers/src/constants.dart';
import 'package:stickers/src/data/load_store.dart';
import 'package:stickers/src/data/sticker.dart';
import 'package:stickers/src/globals.dart';
import 'package:whatsapp_stickers_plus/whatsapp_stickers.dart';

class StickerPack {
  String title;
  String author;
  String id;
  String imageDataVersion;
  bool animated;
  String? publisherWebsite;
  String? privacyPolicyWebsite;
  String? licenseAgreementWebsite;
  List<Sticker> stickers;
  String? trayIcon;

  StickerPack(this.title, this.author, this.id, this.stickers,
      this.imageDataVersion, this.animated,
      {this.trayIcon,
      this.publisherWebsite,
      this.licenseAgreementWebsite,
      this.privacyPolicyWebsite});

  Future<void> sendToWhatsapp() async {
    if (stickers.isEmpty) throw Exception("No stickers!");
    await normalizeStaticStickers();

    ImageEditorOption scale = ImageEditorOption();
    scale.addOption(const ScaleOption(96, 96));
    scale.outputFormat = const OutputFormat.png();
    File? trayIconFile = await ImageEditor.editFileImageAndGetFile(
      file: File(trayIcon ?? stickers.first.source),
      imageEditorOption: scale,
    );
    trayIconFile = await trayIconFile!.rename("$packsDir/$id/tray.png");

    var stickerPack = WhatsappStickers(
      identifier: id,
      name: title,
      publisher: author,
      trayImageFileName: WhatsappStickerImage.fromFile(trayIconFile.path),
      imageDataVersion: imageDataVersion,
      publisherWebsite: publisherWebsite,
      privacyPolicyWebsite: privacyPolicyWebsite,
      licenseAgreementWebsite: licenseAgreementWebsite,
      animatedStickerPack: animated,
    );

    for (var sticker in stickers) {
      stickerPack.addSticker(sticker.getWhatsappStickerImage(), sticker.emojis);
    }

    debugPrint("Adding $title ($id)  v=$imageDataVersion to Whatsapp");
    await stickerPack.sendToWhatsApp();
  }

  void onEdit() {
    savePacks(packs);
    imageDataVersion = (int.parse(imageDataVersion) + 1).toString();
  }

  /// Re-encodes static stickers that exceed WhatsApp's 512x512/100 KB limits.
  ///
  /// Non-square images are scaled preserving their aspect ratio and centered on
  /// a transparent 512x512 canvas instead of being stretched. Animated packs
  /// are pass-through and are never modified.
  Future<int> normalizeStaticStickers() async {
    if (animated) return 0;
    var fixed = 0;

    for (final sticker in stickers) {
      final file = File(sticker.source);
      final bytes = await file.readAsBytes();
      final WebpInfo info;
      try {
        info = probeWebp(bytes);
      } on WebpFormatException {
        throw Exception('Invalid sticker file: ${sticker.source}');
      }
      final isSquare = info.width == PackValidator.stickerSize &&
          info.height == PackValidator.stickerSize;
      if (isSquare && bytes.length <= PackValidator.maxStaticBytes) {
        continue;
      }

      final fit = fitStickerInSquare(
        info.width,
        info.height,
        size: PackValidator.stickerSize,
      );

      final scaleOption = ImageEditorOption();
      scaleOption.addOption(ScaleOption(fit.width, fit.height));
      scaleOption.outputFormat = const OutputFormat.png();
      final intermediate = await ImageEditor.editImage(
        image: bytes,
        imageEditorOption: scaleOption,
      );
      if (intermediate == null) {
        throw Exception('Could not resize sticker: ${sticker.source}');
      }

      Uint8List? encoded;
      for (final quality in [80, 60, 40, 20, 10]) {
        final merge = ImageMergeOption(
          canvasSize: const Size.square(512),
          format: OutputFormat.webp_lossy(quality),
        );
        merge.addImage(
          MergeImageConfig(
            image: MemoryImageSource(intermediate),
            position: ImagePosition(
              Offset(fit.offsetX.toDouble(), fit.offsetY.toDouble()),
              Size(fit.width.toDouble(), fit.height.toDouble()),
            ),
          ),
        );
        encoded = await ImageMerger.mergeToMemory(option: merge);
        if (encoded != null && encoded.length <= PackValidator.maxStaticBytes) {
          break;
        }
      }
      if (encoded == null || encoded.length > PackValidator.maxStaticBytes) {
        throw Exception(
          'Sticker is still larger than 100 KB after normalization: ${sticker.source}',
        );
      }
      await file.writeAsBytes(encoded, flush: true);
      fixed++;
    }

    if (fixed > 0) {
      imageDataVersion = ((int.tryParse(imageDataVersion) ?? 0) + 1).toString();
      savePacks(packs);
      debugPrint('Normalized $fixed stickers in "$title".');
    }
    return fixed;
  }

  Map<String, Object?> toJson() {
    return {
      "id": id,
      "title": title,
      "author": author,
      "imageDataVersion": imageDataVersion,
      "animated": animated,
      "stickers": stickers.map((sticker) => sticker.toJson()).toList(),
      "trayIcon": trayIcon,
      "publisherWebsite": publisherWebsite,
      "privacyPolicyWebsite": privacyPolicyWebsite,
      "licenseAgreementWebsite": licenseAgreementWebsite,
    };
  }

  factory StickerPack.fromJson(Map<String, dynamic> json) {
    return StickerPack(
      json["title"],
      json["author"],
      json["id"],
      (json["stickers"] as List)
          .map((sticker) => Sticker.fromJson(sticker))
          .toList(),
      json["imageDataVersion"],
      json["animated"] ?? false,
      trayIcon: json["trayIcon"],
      publisherWebsite: json["publisherWebsite"],
      privacyPolicyWebsite: json["privacyPolicyWebsite"],
      licenseAgreementWebsite: json["licenseAgreementWebsite"],
    );
  }

  void setTray(String source) {
    Directory parent = Directory("$packsDir/$id/");
    File output = File(
        "$packsDir/$id/tray_${DateTime.now().millisecondsSinceEpoch}.webp");
    if (!parent.existsSync()) parent.createSync(recursive: true);
    File(source).copySync(output.path);
    trayIcon = output.path;
  }
}
