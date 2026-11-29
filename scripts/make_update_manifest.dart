import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

const _defaultRepo = 'Megaantony00/StickerAtelier';

void main(List<String> args) {
  final root = Directory.current;
  final pubspec = File('${root.path}/pubspec.yaml').readAsStringSync();
  final versionMatch =
      RegExp(r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)', multiLine: true)
          .firstMatch(pubspec);
  if (versionMatch == null) {
    stderr.writeln('Cannot read version from pubspec.yaml');
    exit(1);
  }
  final version = versionMatch.group(1)!;

  String? baseUrl;
  for (var i = 0; i < args.length; i++) {
    if (args[i] == '--base-url' && i + 1 < args.length) {
      baseUrl = args[i + 1];
    }
  }
  baseUrl ??= 'https://github.com/$_defaultRepo/releases/download/v$version/';

  final apkDir = Directory('${root.path}/build/app/outputs/flutter-apk');
  if (!apkDir.existsSync()) {
    stderr.writeln('APK directory not found: ${apkDir.path}');
    exit(1);
  }
  final apks = apkDir
      .listSync()
      .whereType<File>()
      .where((file) => file.path.toLowerCase().endsWith('.apk'))
      .where((file) => file.path.toLowerCase().contains('release'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  if (apks.isEmpty) {
    stderr.writeln('No release APKs found in ${apkDir.path}');
    exit(1);
  }

  final notes = _notesForVersion(version);
  final assets = <Map<String, Object?>>[];
  final checksumLines = <String>[];
  for (final apk in apks) {
    final name = apk.uri.pathSegments.last;
    final bytes = apk.readAsBytesSync();
    final hash = sha256.convert(bytes).toString();
    checksumLines.add('$hash  $name');
    assets.add({
      'platform': 'android',
      'abi': _abiFor(name),
      'name': name,
      'url': '$baseUrl$name',
      'sha256': hash,
      'size': bytes.length,
    });
  }

  final manifest = {
    'releases': [
      {
        'version': version,
        'notes': notes,
        'published_at': DateTime.now().toUtc().toIso8601String(),
        'assets': assets,
      },
    ],
  };

  final outputDir = Directory('${root.path}/build/update');
  outputDir.createSync(recursive: true);
  File('${outputDir.path}/update-manifest.json')
      .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(manifest));
  File('${outputDir.path}/SHA256SUMS.txt')
      .writeAsStringSync('${checksumLines.join('\n')}\n');
  File('${outputDir.path}/RELEASE_NOTES.md').writeAsStringSync(notes);

  stdout.writeln('Version: $version');
  stdout.writeln('Assets: ${apks.length}');
  stdout.writeln('Manifest: ${outputDir.path}/update-manifest.json');
  stdout.writeln('Checksums: ${outputDir.path}/SHA256SUMS.txt');
}

String _notesForVersion(String version) {
  final changelog = File('CHANGELOG.md');
  if (!changelog.existsSync()) return '';
  final lines = changelog.readAsLinesSync();
  final buffer = <String>[];
  var inside = false;
  for (final line in lines) {
    if (line.startsWith('## ')) {
      if (inside) break;
      inside = line.substring(3).trim().startsWith(version);
      continue;
    }
    if (inside) buffer.add(line);
  }
  return buffer.join('\n').trim();
}

String _abiFor(String name) {
  final lower = name.toLowerCase();
  if (lower.contains('arm64-v8a')) return 'arm64-v8a';
  if (lower.contains('armeabi-v7a')) return 'armeabi-v7a';
  if (lower.contains('x86_64')) return 'x86_64';
  return 'universal';
}
