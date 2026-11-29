# StickerAtelier

Offline-first WhatsApp sticker pack studio for Android. GPLv3 fork of
[lolocomotive/stickers](https://github.com/lolocomotive/stickers).

- Android 8+ (`minSdk 26`), target SDK 36
- Flutter UI, Kotlin/NDK media pipeline
- GitHub-only distribution
- No ads, no accounts, no telemetry
- Static editor, import/export, import from the WhatsApp sticker folder
- Import `.zip`, `.wastickers` and `.enc` packs, or a whole folder of WebP stickers
- Import opens directly in the WhatsApp Sticker Packs folder
- Start a new sticker from an existing one
- Long-press a pack and drag to select and delete several packs
- Background color for text layers in the static editor
- Automatic static normalization: 512×512, ≤100 KB, 96×96 tray icon
- Animated packs are read-only (pass-through, frames are never modified)

## Layout

```
lib/                 Flutter app
android/             Android integration and WhatsApp provider
packages/pack_core/  portable core
third_party/         forked and vendored dependencies
docs/                plan and documentation
_input/              local test material, gitignored
```

## Screenshots

| Library | Animated pack (read-only) | Editor | Settings |
|---|---|---|---|
| ![](docs/screenshots/library.png) | ![](docs/screenshots/animated-pack.png) | ![](docs/screenshots/editor.png) | ![](docs/screenshots/settings.png) |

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
$env:FLUTTER = "$env:USERPROFILE\Documents\Toolchains\flutter-3.38\flutter\bin\flutter.bat"
& $env:FLUTTER pub get
& $env:FLUTTER build apk --release
```

Or:

```powershell
.\scripts\build.ps1
```

The universal release APK is about 60 MB because it contains native libraries
for every ABI. With `--split-per-abi` each APK is about 20-24 MB:

```powershell
flutter build apk --release --split-per-abi
```

The package is `dev.stickeratelier.app`; the provider authority is
`dev.stickeratelier.app.stickercontentprovider`.

## Updates

The app has an internal updater. The manifest URL is configurable from
**Settings → Update source** or at build time:

```bash
flutter build apk --release \
  --dart-define=UPDATE_MANIFEST_URL=https://api.github.com/repos/Megaantony00/StickerAtelier/releases
```

The default points to the `Megaantony00/StickerAtelier` GitHub Releases API; change it in Settings or with the `--dart-define` above if the repository path differs. The updater also
accepts a JSON manifest with a `releases` array; see
[`docs/update-manifest.example.json`](docs/update-manifest.example.json). Each
release must provide an Android APK and a SHA-256 checksum, either as the
asset `digest` field, a `sha256` field in a custom manifest, or a
`SHA256SUMS.txt` / `checksums.txt` asset.

The changelog is cumulative: if the installed version is several releases
behind, all notes after the installed version are shown. The APK is downloaded
only after the user asks for it, its SHA-256 is verified, and installation is
confirmed through the Android package installer. There is no silent install.

## Privacy

The **release** build includes `INTERNET` and `REQUEST_INSTALL_PACKAGES` only
for the updater. The network is used when the user checks for updates or
downloads one; the app has no telemetry, no ads and no accounts. Update checks
are manual and never install anything without confirmation.

Google Fonts search is optional and requires a key passed at build time with
`--dart-define=GOOGLE_FONTS_API_KEY=...`; bundled fonts work without it. No
personal data is committed: `_input/` is gitignored.

## License

GPL-3.0. This project is derived from `lolocomotive/stickers` (GPL-3.0) and
keeps the original attributions. Vendored dependencies in `third_party/` keep
their respective licenses.

StickerAtelier is not affiliated with, associated with, or endorsed by
WhatsApp/Meta. "WhatsApp" is a trademark of its respective owners.
