import 'dart:ffi';
import 'dart:io';

const String defaultUpdateManifestUrl = String.fromEnvironment(
  'UPDATE_MANIFEST_URL',
  defaultValue:
      'https://api.github.com/repos/Megaantony00/StickerAtelier/releases',
);

const String updateMethodChannel = 'de.loicezt.stickers/updater';

String currentAbiName() {
  if (!Platform.isAndroid) return 'universal';
  final abi = Abi.current();
  if (abi == Abi.androidArm64) return 'arm64-v8a';
  if (abi == Abi.androidArm) return 'armeabi-v7a';
  if (abi == Abi.androidX64) return 'x86_64';
  if (abi == Abi.androidIA32) return 'x86';
  return 'universal';
}
