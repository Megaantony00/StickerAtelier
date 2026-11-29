import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  final Map<String, GlobalKey> _packKeys = <String, GlobalKey>{};
  final GlobalKey _selectionOverlayKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();
  Timer? _autoScrollTimer;
  Offset? _dragPosition;
  double _autoScrollDelta = 0;
  String? _lastDragPackId;

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  GlobalKey _keyForPack(String id) =>
      _packKeys.putIfAbsent(id, () => GlobalKey());

  void _exitSelection() {
    _endDrag();
    setState(() {
      _selectionMode = false;
      _selectedPackIds.clear();
    });
  }

  void _enterSelection(StickerPack pack) {
    if (_selectionMode) return;
    HapticFeedback.mediumImpact();
    _lastDragPackId = pack.id;
    setState(() {
      _selectionMode = true;
      _selectedPackIds.add(pack.id);
    });
  }

  void _togglePack(StickerPack pack) {
    setState(() {
      if (!_selectedPackIds.add(pack.id)) {
        _selectedPackIds.remove(pack.id);
      }
      if (_selectedPackIds.isEmpty) {
        _selectionMode = false;
        _lastDragPackId = null;
      }
    });
  }

  String? _packIdAt(Offset globalPosition) {
    for (final entry in _packKeys.entries) {
      final box = entry.value.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) continue;
      final rect = box.localToGlobal(Offset.zero) & box.size;
      if (rect.contains(globalPosition)) return entry.key;
    }
    return null;
  }

  void _selectAt(Offset globalPosition) {
    final id = _packIdAt(globalPosition);
    if (id == null || id == _lastDragPackId) return;
    _lastDragPackId = id;
    if (_selectedPackIds.contains(id)) return;
    setState(() {
      _selectedPackIds.add(id);
    });
  }

  void _updateDrag(Offset globalPosition) {
    _dragPosition = globalPosition;
    _selectAt(globalPosition);

    final box =
        _selectionOverlayKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return;
    final local = box.globalToLocal(globalPosition);
    const edge = 72.0;
    var delta = 0.0;
    if (local.dy < edge) {
      delta = -18;
    } else if (local.dy > box.size.height - edge) {
      delta = 18;
    }
    _setAutoScroll(delta);
  }

  void _setAutoScroll(double delta) {
    _autoScrollDelta = delta;
    if (delta == 0) {
      _autoScrollTimer?.cancel();
      _autoScrollTimer = null;
      return;
    }
    _autoScrollTimer ??= Timer.periodic(const Duration(milliseconds: 32), (_) {
      if (!_scrollController.hasClients) return;
      final position = _scrollController.position;
      final target = (_scrollController.offset + _autoScrollDelta)
          .clamp(position.minScrollExtent, position.maxScrollExtent);
      if (target == _scrollController.offset) return;
      _scrollController.jumpTo(target);
      final dragPosition = _dragPosition;
      if (dragPosition != null) _selectAt(dragPosition);
    });
  }

  void _endDrag() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;
    _autoScrollDelta = 0;
    _dragPosition = null;
    _lastDragPackId = null;
  }

  void _togglePackAt(Offset globalPosition) {
    final id = _packIdAt(globalPosition);
    if (id == null) return;
    for (final pack in packs) {
      if (pack.id == id) {
        _togglePack(pack);
        return;
      }
    }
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

    final selected =
        packs.where((pack) => _selectedPackIds.contains(pack.id)).toList();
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
    _endDrag();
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
            ListTile(
              leading: const Icon(Icons.folder_open),
              title: Text(l10n.importFolder),
              subtitle: Text(l10n.importFolderHint),
              onTap: () => Navigator.pop(context, 'folder'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'pack') await _importPackFile();
    if (choice == 'whatsapp') await _importWhatsAppStickers();
    if (choice == 'folder') await _importStickerFolder();
  }

  Future<void> _importPackFile() async {
    final l10n = AppLocalizations.of(context)!;
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowMultiple: true,
      dialogTitle: l10n.selectPack,
    );
    if (result == null) return;
    for (final file in result.files) {
      if (file.path == null) continue;
      try {
        await importAnyPack(
          File(file.path!),
          animatedSuffix: l10n.animatedPack,
        );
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
      final archives = files.where(_isArchiveFile).toList();
      final images = files.where((file) => !_isArchiveFile(file)).toList();
      for (final archive in archives) {
        await importAnyPack(archive, animatedSuffix: l10n.animatedPack);
      }
      if (images.isNotEmpty) {
        await importWhatsAppStickerFiles(
          images,
          staticName: l10n.whatsappImportStatic,
          animatedName: l10n.whatsappImportAnimated,
        );
      }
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

  Future<void> _importStickerFolder() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final folder = await pickWhatsAppStickerFolder();
      if (folder == null || folder.files.isEmpty) return;
      await importWhatsAppStickerFiles(
        folder.files,
        staticName: folder.name,
        animatedName: '${folder.name} (${l10n.animatedPack})',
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

  bool _isArchiveFile(File file) {
    final path = file.path.toLowerCase();
    return path.endsWith('.zip') ||
        path.endsWith('.enc') ||
        path.endsWith('.wastickers') ||
        path.endsWith('.stickify');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final allSelected =
        packs.isNotEmpty && _selectedPackIds.length == packs.length;
    final Widget child = packs.isEmpty
        ? Padding(
            padding: const EdgeInsets.fromLTRB(8, 36, 8, 0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  l10n.noPacks,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                Opacity(
                  opacity: .8,
                  child: Text(
                    l10n.clickOnTheBottomRightToAddAStickerPack,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          )
        : Stack(
            children: [
              ListView.separated(
                controller: _scrollController,
                separatorBuilder: (context, index) => Container(),
                itemBuilder: (context, index) {
                  final pack = packs[index];
                  return StickerPackPreviewCard(
                    key: _keyForPack(pack.id),
                    pack,
                    () {
                      setState(() {});
                    },
                    selectionMode: _selectionMode,
                    selected: _selectedPackIds.contains(pack.id),
                    onSelectionChanged: () => _togglePack(pack),
                    onLongPressStart: (_) => _enterSelection(pack),
                    onLongPressMoveUpdate: (details) =>
                        _updateDrag(details.globalPosition),
                    onLongPressEnd: (_) => _endDrag(),
                    onLongPressCancel: _endDrag,
                  );
                },
                itemCount: packs.length,
              ),
              if (_selectionMode)
                Positioned.fill(
                  child: GestureDetector(
                    key: _selectionOverlayKey,
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (details) => _togglePackAt(details.globalPosition),
                    onPanStart: (details) {
                      _lastDragPackId = null;
                      _updateDrag(details.globalPosition);
                    },
                    onPanUpdate: (details) =>
                        _updateDrag(details.globalPosition),
                    onPanEnd: (_) => _endDrag(),
                    onPanCancel: _endDrag,
                  ),
                ),
            ],
          );

    return PopScope(
      canPop: !_selectionMode,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _selectionMode) _exitSelection();
      },
      child: DefaultSliverActivity(
        actions: _selectionMode
            ? [
                IconButton(
                  tooltip: allSelected ? l10n.clearSelection : l10n.selectAll,
                  onPressed: _selectAll,
                  icon: Icon(allSelected ? Icons.deselect : Icons.select_all),
                ),
                IconButton(
                  tooltip: l10n.delete,
                  onPressed:
                      _selectedPackIds.isEmpty ? null : _deleteSelectedPacks,
                  icon: const Icon(Icons.delete),
                ),
                IconButton(
                  tooltip: l10n.clearSelection,
                  onPressed: _exitSelection,
                  icon: const Icon(Icons.close),
                ),
              ]
            : [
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
        child: child,
      ),
    );
  }
}
