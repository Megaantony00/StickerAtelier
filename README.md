# StickerAtelier

Offline WhatsApp sticker pack studio for Android. GPLv3 fork of
[lolocomotive/stickers](https://github.com/lolocomotive/stickers), in active
development.

- Android 8+ (`minSdk 26`), target SDK 36
- Flutter UI, Kotlin/NDK media pipeline
- GitHub-only distribution
- No ads, no accounts, no telemetry
- Static editor, import/export, import from the WhatsApp sticker folder
- Automatic static normalization: 512×512, ≤100 KB, 96×96 tray icon
- Animated packs are read-only (pass-through, frames are never modified)
- English and Italian UI; uses the system language on first launch, with
  English fallback

## Status

Phase 0 is complete: fork, rebrand, vendored dependencies, CI, green debug and
release builds, and a successful install/launch on the test tablet. `pack_core`
contains models, validation, the WebP probe and the `.wastickers`/ZIP codecs,
covered by 37 tests. Import/export is integrated and verified on the tablet with
real packs, including automatic tray generation when the icon is missing. The
ContentProvider was also verified with WhatsApp for both a static and an
animated demo pack: the animated pack was added, its preview animated, and a
sticker was sent and delivered.

Recent additions: multi-select import from the WhatsApp sticker folder
(static and animated files are split into separate packs), automatic
normalization of static stickers before sending, and a read-only mode for
animated packs. The app suite has 7 tests (translations, WhatsApp import and
animated-pack read-only behavior); `pack_core` has 37. Next steps: polish the
UI/editor and add the internal updater. The full plan is in
[`docs/PIANO.md`](docs/PIANO.md); known bugs and regression checks are in
[`BUGFIXES.md`](BUGFIXES.md).

## Layout

```
lib/                 Flutter app
android/             Android integration and WhatsApp provider
packages/pack_core/  portable core (in development)
third_party/         forked and vendored dependencies
docs/                plan and documentation
_input/              local test material, gitignored
```

## Local build

Requirements:

- Flutter 3.38.10 (stable)
- JDK 21
- Android SDK 36
- NDK `29.0.14206865`
- CMake `3.22.1`

Commands:

```bash
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter build apk --debug
flutter build apk --release
```

Portable core tests:

```bash
cd packages/pack_core
dart pub get
dart test
```

On Windows, using the project-local SDK:

```powershell
$env:JAVA_HOME = 'C:\Program Files\Java\jdk-21'
.\.tools\flutter-3.38\flutter\bin\flutter.bat pub get
.\.tools\flutter-3.38\flutter\bin\flutter.bat build apk --debug
```

Or:

```powershell
.\scripts\build.ps1
```

The universal release APK is about 60 MB because it contains native libraries
for every ABI. With `--split-per-abi` each APK is about 20-24 MB:

```powershell
.\scripts\build.ps1
.\tools\flutter-3.38\flutter\bin\flutter.bat build apk --release --split-per-abi
```

The debug APK is installed on the test device with ADB. The package is
`dev.stickeratelier.app`; the provider authority is
`dev.stickeratelier.app.stickercontentprovider`.

## Privacy

The **release** build does not include `INTERNET` or `ACCESS_NETWORK_STATE` and
does not send data. The **debug** build includes `INTERNET` for the Flutter
tooling (hot reload/VM service). Google Fonts search is optional and requires a
key passed at build time with
`--dart-define=GOOGLE_FONTS_API_KEY=...`; bundled fonts work without it. No
personal data is committed: `_input/` is gitignored.

The internal updater is planned but not implemented yet. When added, it will
use a configurable GitHub Releases manifest, show a cumulative changelog and
require user confirmation before installation; it will be the only case where
the release build uses the network, with explicit consent.

## Graphics

The app icon is still the upstream one. Prompts for the final icon and for the
coherent horizontal README/demo images are in
[`docs/ASSET_PROMPTS.md`](docs/ASSET_PROMPTS.md): pick the icon first, then use
it as the reference for every other image.

## License

GPL-3.0. This project is derived from `lolocomotive/stickers` (GPL-3.0) and
keeps the original attributions. Vendored dependencies in `third_party/` keep
their respective licenses.

StickerAtelier is not affiliated with, associated with, or endorsed by
WhatsApp/Meta. "WhatsApp" is a trademark of its respective owners.
