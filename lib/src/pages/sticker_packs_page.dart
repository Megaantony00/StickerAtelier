import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:stickers/generated/intl/app_localizations.dart';
import 'package:stickers/src/constants.dart';
import 'package:stickers/src/data/load_store.dart';
import 'package:stickers/src/data/whatsapp_stickers_importer.dart';
import 'package:stickers/src/dialogs/create_pack_dialog.dart';
import 'package:stickers/src/dialogs/error_dialog.dart';
import 'package:stickers/src/globals.dart';
import 'package:stickers/src/pages/default_page.dart';
import 'package:stickers/src/widgets/sticker_pack_preview_card.dart';

class StickerPacksPage extends StatefulWidget {
  const StickerPacksPage({super.key});

  static const routeName = "/";

  @override
  State<StickerPacksPage> createState() => StickerPacksPageState();
}

class StickerPacksPageState extends State<StickerPacksPage> {
  @override
  initState() {
    super.initState();
    homeState = this;
  }

  void update() {
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _showImportOptions() async {
    final l10n = AppLocalizations.of(context)!;
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.folder_zip),
              title: Text(l10n.importPackFile),
              onTap: () => Navigator.pop(context, 'pack'),
            ),
            ListTile(
              leading: const Icon(Icons.chat),
              title: Text(l10n.importWhatsAppStickers),
              subtitle: Text(l10n.importWhatsAppStickersHint),
              onTap: () => Navigator.pop(context, 'whatsapp'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'pack') await _importPackFile();
    if (choice == 'whatsapp') await _importWhatsAppStickers();
  }

  Future<void> _importPackFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowMultiple: true,
      dialogTitle: AppLocalizations.of(context)!.selectPack,
    );
    if (result == null) return;
    for (final file in result.files) {
      if (file.path == null) continue;
      try {
        await importPack(File(file.path!));
        if (mounted) setState(() {});
      } on Exception catch (error, stack) {
        debugPrint(error.toString());
        debugPrintStack(stackTrace: stack);
        if (!mounted) return;
        showDialog(
          context: context,
          builder: (context) => ErrorDialog(
            title: AppLocalizations.of(context)!.couldntImportPack,
            message: AppLocalizations.of(context)!.checkPack,
          ),
        );
      }
    }
    if (mounted) setState(() {});
  }

  Future<void> _importWhatsAppStickers() async {
    final l10n = AppLocalizations.of(context)!;
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowMultiple: true,
      dialogTitle: l10n.selectStickers,
    );
    if (result == null) return;
    final files = result.files
        .where((file) => file.path != null)
        .map((file) => File(file.path!))
        .toList();
    if (files.isEmpty) return;
    try {
      await importWhatsAppStickerFiles(
        files,
        staticName: l10n.whatsappImportStatic,
        animatedName: l10n.whatsappImportAnimated,
      );
      if (mounted) setState(() {});
    } on Exception catch (error, stack) {
      debugPrint(error.toString());
      debugPrintStack(stackTrace: stack);
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => ErrorDialog(
          title: l10n.couldntImportPack,
          message: l10n.noValidStickers,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultSliverActivity(
      actions: [
        IconButton(
          tooltip: AppLocalizations.of(context)!.settings,
          onPressed: () {
            Navigator.of(context).pushNamed("/settings");
          },
          icon: const Icon(Icons.settings),
        )
      ],
      fab: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton(
            tooltip: AppLocalizations.of(context)!.import,
            onPressed: _showImportOptions,
            mini: true,
            child: const Icon(Icons.upload_file),
          ),
          SizedBox(
            width: 8,
          ),
          FloatingActionButton.extended(
            backgroundColor: Theme.of(context).colorScheme.primary,
            onPressed: () {
              showDialog(
                  context: context,
                  builder: (_) => CreatePackDialog(packs)).then(
                (_) => setState(() {
                  savePacks(packs);
                }),
              );
            },
            icon: Icon(
              Icons.add,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
            label: Text(
              AppLocalizations.of(context)!.createPack,
              style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
            ),
          ),
        ],
      ),
      title: AppLocalizations.of(context)?.pTitle ?? localizationUnavailable,
      child: packs.isEmpty
          ? Padding(
              padding: const EdgeInsets.fromLTRB(8, 36, 8, 0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.noPacks,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  Opacity(
                    opacity: .8,
                    child: Text(
                      AppLocalizations.of(context)!
                          .clickOnTheBottomRightToAddAStickerPack,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              separatorBuilder: (context, index) => Container(),
              itemBuilder: (context, index) =>
                  StickerPackPreviewCard(packs[index], () {
                setState(() {});
              }),
              itemCount: packs.length,
            ),
    );
  }
}
