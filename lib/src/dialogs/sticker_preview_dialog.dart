import 'dart:io';

import 'package:flutter/material.dart';
import 'package:stickers/generated/intl/app_localizations.dart';
import 'package:stickers/src/checker_painter.dart';
import 'package:stickers/src/data/sticker_pack.dart';

/// Read-only sticker preview used for animated packs.
///
/// Animated packs are pass-through: frames are never edited or re-encoded by
/// StickerAtelier, so this dialog only shows the sticker and its metadata.
class StickerPreviewDialog extends StatelessWidget {
  final StickerPack pack;
  final int index;

  const StickerPreviewDialog(this.pack, this.index, {super.key});

  @override
  Widget build(BuildContext context) {
    final sticker = pack.stickers[index];
    return AlertDialog(
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 4, 0, 8),
              child: Text(
                sticker.emojis.join(' '),
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
              ),
              clipBehavior: Clip.antiAlias,
              child: CustomPaint(
                painter: CheckerPainter(context),
                child: Image.file(File(sticker.source)),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lock_outline, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.animatedPackReadOnly,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppLocalizations.of(context)!.done),
        ),
      ],
    );
  }
}
