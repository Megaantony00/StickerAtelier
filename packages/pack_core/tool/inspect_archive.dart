import 'dart:io';

import 'package:pack_core/pack_core.dart';

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run tool/inspect_archive.dart <pack.zip>');
    exitCode = 64;
    return;
  }

  const codec = PackArchiveCodec();
  final file = File(args.first);
  final pack = codec.decode(file.readAsBytesSync());
  final result = PackValidator().validate(pack.info);

  print('file=${file.path}');
  print('title=${pack.info.title}');
  print('author=${pack.info.author}');
  print('identifier=${pack.info.identifier}');
  print('animated=${pack.info.animated}');
  print('stickers=${pack.info.stickers.length}');
  print('assets=${pack.assets.length}');
  if (pack.info.trayIcon == null) {
    print('tray=missing');
  } else {
    final tray = pack.info.trayIcon!;
    print('tray=${tray.width}x${tray.height} bytes=${tray.byteLength}');
  }
  if (result.isValid) {
    print('validation=ok');
  } else {
    for (final issue in result.issues) {
      print('validation_error=${issue.code}: ${issue.message}');
    }
  }
}
