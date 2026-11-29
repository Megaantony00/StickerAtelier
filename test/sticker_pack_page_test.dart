import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stickers/generated/intl/app_localizations.dart';
import 'package:stickers/src/data/sticker.dart';
import 'package:stickers/src/data/sticker_pack.dart';
import 'package:stickers/src/dialogs/sticker_preview_dialog.dart';
import 'package:stickers/src/pages/sticker_pack_page.dart';

void main() {
  testWidgets('animated packs hide add tile and open read-only preview',
      (tester) async {
    final source = File('test/fixtures/animated.webp').absolute.path;
    final pack = StickerPack(
      'Demo',
      'StickerAtelier',
      'demo_animated',
      [
        Sticker(source, const ['😀']),
        Sticker(source, const ['😀']),
        Sticker(source, const ['😀']),
      ],
      '1',
      true,
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: StickerPackPage(pack, () {}),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.add), findsNothing);
    expect(
      find.text(
        'Animated pack: read-only. Frame editing is not supported.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byType(Image).first);
    await tester.pumpAndSettle();

    expect(find.byType(StickerPreviewDialog), findsOneWidget);
    expect(
      find.text(
        'Animated pack: read-only. Frame editing is not supported.',
      ),
      findsNWidgets(2),
    );
  });
}
