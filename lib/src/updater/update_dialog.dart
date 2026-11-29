import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:stickers/generated/intl/app_localizations.dart';
import 'package:stickers/src/settings/settings_controller.dart';
import 'package:stickers/src/updater/update_models.dart';
import 'package:stickers/src/updater/update_service.dart';

Future<void> showUpdateDialog(
  BuildContext context, {
  required SettingsController controller,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => UpdateDialog(controller: controller),
  );
}

class UpdateDialog extends StatefulWidget {
  const UpdateDialog({super.key, required this.controller});

  final SettingsController controller;

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

enum _UpdatePhase {
  checking,
  upToDate,
  available,
  downloading,
  ready,
  error,
}

class _UpdateDialogState extends State<UpdateDialog> {
  final UpdateService _service = UpdateService();
  late AppLocalizations _l10n;

  _UpdatePhase _state = _UpdatePhase.checking;
  AvailableUpdate? _update;
  String? _currentVersion;
  String? _error;
  int _received = 0;
  int? _total;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l10n = AppLocalizations.of(context)!;
  }

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    setState(() {
      _state = _UpdatePhase.checking;
      _error = null;
      _update = null;
    });
    try {
      final currentVersion = await _service.currentVersion();
      final update = await _service.check(
        manifestUrl: widget.controller.updateManifestUrl,
        currentVersion: currentVersion,
      );
      if (!mounted) return;
      setState(() {
        _currentVersion = currentVersion;
        _update = update;
        _state =
            update == null ? _UpdatePhase.upToDate : _UpdatePhase.available;
      });
    } on UpdateException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _state = _UpdatePhase.error;
      });
    } on SocketException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _state = _UpdatePhase.error;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _state = _UpdatePhase.error;
      });
    }
  }

  Future<void> _downloadAndInstall() async {
    final update = _update;
    if (update == null) return;
    if (update.asset == null) {
      setState(() {
        _error = _l10n.updateNoAsset;
        _state = _UpdatePhase.error;
      });
      return;
    }

    setState(() {
      _state = _UpdatePhase.downloading;
      _error = null;
      _received = 0;
      _total = update.asset!.size;
    });
    try {
      final asset = await _service.resolveChecksum(update);
      final file = await _service.download(
        asset,
        onProgress: (received, total) {
          if (!mounted) return;
          setState(() {
            _received = received;
            _total = total;
          });
        },
      );
      if (!mounted) return;
      setState(() => _state = _UpdatePhase.ready);

      final install = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(_l10n.installUpdateTitle),
          content: Text(_l10n.installUpdateMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(_l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(_l10n.installUpdateTitle),
            ),
          ],
        ),
      );
      if (install != true) {
        if (mounted) setState(() => _state = _UpdatePhase.available);
        return;
      }

      final canInstall = await _service.canInstallPackages();
      if (!canInstall) {
        if (mounted) await _showPermissionDialog();
        if (mounted) setState(() => _state = _UpdatePhase.available);
        return;
      }
      await _service.installApk(file);
      if (mounted) Navigator.of(context).pop();
    } on PlatformException catch (error) {
      if (!mounted) return;
      if (error.code == 'INSTALL_PERMISSION_REQUIRED') {
        await _showPermissionDialog();
        if (mounted) setState(() => _state = _UpdatePhase.available);
        return;
      }
      setState(() {
        _error = error.message ?? error.code;
        _state = _UpdatePhase.error;
      });
    } on UpdateException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _state = _UpdatePhase.error;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _state = _UpdatePhase.error;
      });
    }
  }

  Future<void> _showPermissionDialog() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_l10n.installPermissionTitle),
        content: Text(_l10n.installPermissionMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(_l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_l10n.openSettings),
          ),
        ],
      ),
    );
    if (open == true) {
      await _service.openInstallSettings();
    }
  }

  Future<void> _editSource() async {
    await showUpdateSourceDialog(context, controller: widget.controller);
    if (mounted) await _check();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        _state == _UpdatePhase.upToDate
            ? _l10n.upToDate
            : _l10n.checkForUpdates,
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(child: _buildContent()),
      ),
      actions: [
        TextButton(
          onPressed: _editSource,
          child: Text(_l10n.updateSource),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(_l10n.close),
        ),
      ],
    );
  }

  Widget _buildContent() {
    switch (_state) {
      case _UpdatePhase.checking:
        return _centeredProgress(_l10n.updateChecking);
      case _UpdatePhase.upToDate:
        return _centeredMessage(
          Icons.check_circle_outline,
          _l10n.upToDate,
          _l10n.currentVersionLabel(_currentVersion ?? ''),
          color: Colors.green,
        );
      case _UpdatePhase.error:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text(_l10n.updateError,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SelectableText(_error ?? ''),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _check,
              child: Text(_l10n.retry),
            ),
          ],
        );
      case _UpdatePhase.available:
      case _UpdatePhase.downloading:
      case _UpdatePhase.ready:
        return _buildUpdateContent();
    }
  }

  Widget _centeredProgress(String label) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(label),
        ],
      );

  Widget _centeredMessage(
    IconData icon,
    String title,
    String subtitle, {
    Color? color,
  }) =>
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 48,
            color: color ?? Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style:
                Theme.of(context).textTheme.titleMedium?.copyWith(color: color),
          ),
          const SizedBox(height: 4),
          Text(subtitle, textAlign: TextAlign.center),
        ],
      );

  Widget _buildUpdateContent() {
    final update = _update!;
    final asset = update.asset;
    final downloading = _state == _UpdatePhase.downloading;
    final ready = _state == _UpdatePhase.ready;
    final progress = _total != null && _total! > 0
        ? (_received / _total!).clamp(0.0, 1.0)
        : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _l10n.updateAvailable,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(_l10n.currentVersionLabel(_currentVersion ?? '')),
        Text(_l10n.latestVersionLabel(update.latest.version)),
        if (asset != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '${asset.name} · ${_formatBytes(asset.size)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        const SizedBox(height: 16),
        Text(
          _l10n.releaseNotes,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        Container(
          constraints: const BoxConstraints(maxHeight: 220),
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: SingleChildScrollView(
            child: SelectableText(update.changelog),
          ),
        ),
        if (downloading || ready) ...[
          const SizedBox(height: 16),
          LinearProgressIndicator(value: ready ? 1 : progress),
          const SizedBox(height: 8),
          Text(
            ready
                ? _l10n.updateDownloaded
                : '${_l10n.downloadingUpdate} ${_formatBytes(_received)}'
                    '${_total != null ? ' / ${_formatBytes(_total!)}' : ''}',
            textAlign: TextAlign.center,
          ),
        ],
        if (!downloading && !ready) ...[
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: asset == null ? null : _downloadAndInstall,
            icon: const Icon(Icons.system_update_alt),
            label: Text(_l10n.downloadAndInstall),
          ),
        ],
      ],
    );
  }

  String _formatBytes(int? bytes) {
    if (bytes == null || bytes <= 0) return '';
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    if (bytes >= 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }
    return '$bytes B';
  }
}

Future<void> showUpdateSourceDialog(
  BuildContext context, {
  required SettingsController controller,
}) async {
  final result = await showDialog<String>(
    context: context,
    builder: (_) => _UpdateSourceDialog(
      initialUrl: controller.updateManifestUrl,
    ),
  );
  if (result != null && result.isNotEmpty) {
    await controller.updateUpdateManifestUrl(result);
  }
}

class _UpdateSourceDialog extends StatefulWidget {
  const _UpdateSourceDialog({required this.initialUrl});

  final String initialUrl;

  @override
  State<_UpdateSourceDialog> createState() => _UpdateSourceDialogState();
}

class _UpdateSourceDialogState extends State<_UpdateSourceDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialUrl);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.updateSource),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            labelText: l10n.updateManifestUrl,
            helperText: l10n.updateSourceHint,
          ),
          validator: (value) {
            final uri = Uri.tryParse(value?.trim() ?? '');
            if (uri == null ||
                !uri.hasScheme ||
                (uri.scheme != 'https' && uri.scheme != 'http')) {
              return l10n.pleaseEnterAValidUrl;
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() != true) return;
            Navigator.pop(context, _controller.text.trim());
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
