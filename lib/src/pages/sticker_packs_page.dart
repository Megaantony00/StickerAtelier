import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:stickers/generated/intl/app_localizations.dart';
import 'package:stickers/src/constants.dart';
import 'package:stickers/src/data/load_store.dart';
import 'package:stickers/src/data/sticker_pack.dart';
import 'package:stickers/src/data/whatsapp_picker.dart';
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

  bool _selectionMode = false;
  final Set<String> _selectedPackIds = <String>{};

  void _toggleSelectionMode() {
    setState(() {
      _selectionMode = !_selectionMode;
      if (!_selectionMode) _selectedPackIds.clear();
    });
  }

  void _togglePack(StickerPack pack) {
    setState(() {
      if (!_selectedPackIds.add(pack.id)) {
        _selectedPackIds.remove(pack.id);
      }
    });
  }

  void _selectAll() {
    setState(() {
      if (_selectedPackIds.length == packs.length) {
        _selectedPackIds.clear();
      } else {
        _selectedPackIds
          ..clear()
          ..addAll(packs.map((pack) => pack.id));
      }
    });
  }

  Future<void> _deleteSelectedPacks() async {
    if (_selectedPackIds.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    final count = _selectedPackIds.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteSelectedPacks),
        content: Text(l10n.deleteSelectedPacksMessage(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final selected = packs
        .where((pack) => _selectedPackIds.contains(pack.id))
        .toList();
    for (final pack in selected) {
      packs.remove(pack);
      try {
        await Directory('$packsDir/${pack.id}').delete(recursive: true);
      } on FileSystemException {
        // The directory may already be gone.
      }
    }
    savePacks(packs);
    if (!mounted) return;
    setState(() {
      _selectedPackIds.clear();
      _selectionMode = false;
    });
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
    try {
      final files = await pickWhatsAppStickerFiles();
      if (files.isEmpty) return;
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
    final l10n = AppLocalizations.of(context)!;
    final allSelected =
        packs.isNotEmpty && _selectedPackIds.length == packs.length;
    return DefaultSliverActivity(
      actions: _selectionMode
          ? [
              IconButton(
                tooltip: allSelected ? l10n.clearSelection : l10n.selectAll,
                onPressed: _selectAll,
                icon: Icon(allSelected ? Icons.deselect : Icons.select_all),
              ),
              IconButton(
                tooltip: l10n.delete,
                onPressed: _selectedPackIds.isEmpty
                    ? null
                    : _deleteSelectedPacks,
                icon: const Icon(Icons.delete),
              ),
              IconButton(
                tooltip: l10n.clearSelection,
                onPressed: _toggleSelectionMode,
                icon: const Icon(Icons.close),
              ),
            ]
          : [
              if (packs.isNotEmpty)
                IconButton(
                  tooltip: l10n.selectPacks,
                  onPressed: _toggleSelectionMode,
                  icon: const Icon(Icons.checklist),
                ),
              IconButton(
                tooltip: l10n.settings,
                onPressed: () {
                  Navigator.of(context).pushNamed("/settings");
                },
                icon: const Icon(Icons.settings),
              ),
            ],
      fab: _selectionMode
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FloatingActionButton(
                  tooltip: l10n.import,
                  onPressed: _showImportOptions,
                  mini: true,
                  child: const Icon(Icons.upload_file),
                ),
                SizedBox(width: 8),
                FloatingActionButton.extended(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => CreatePackDialog(packs),
                    ).then(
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
                    l10n.createPack,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ),
              ],
            ),
      title: _selectionMode
          ? l10n.selectedPacks(_selectedPackIds.length)
          : l10n.pTitle,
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
                      AppLocalizations.of(
                        context,
                      )!.clickOnTheBottomRightToAddAStickerPack,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              separatorBuilder: (context, index) => Container(),
              itemBuilder: (context, index) {
                final pack = packs[index];
                return StickerPackPreviewCard(
                  pack,
                  () {
                    setState(() {});
                  },
                  selectionMode: _selectionMode,
                  selected: _selectedPackIds.contains(pack.id),
                  onSelectionChanged: () => _togglePack(pack),
                );
              },
              itemCount: packs.length,
            ),
    );
  }
}
