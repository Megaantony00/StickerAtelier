# StickerAtelier

Studio offline per sticker pack WhatsApp su Android. Fork GPLv3 di
[lolocomotive/stickers](https://github.com/lolocomotive/stickers), in sviluppo.

- Android 8+ (`minSdk 26`), target SDK 36
- Flutter per la UI, Kotlin/NDK per la pipeline media
- Distribuzione solo GitHub
- Nessuna pubblicità, nessun account, nessuna telemetria
- Editor statico, import/export, animati in pass-through

## Stato

Fase 0 in corso: fork, rebrand, dipendenze vendorizzate, CI e prima build
debug. Il piano completo è in [`docs/PIANO.md`](docs/PIANO.md); i bug noti e le
regressioni sono in [`BUGFIXES.md`](BUGFIXES.md).

## Struttura

```
lib/                 app Flutter
android/             integrazione Android e provider WhatsApp
packages/pack_core/  core portabile (in arrivo)
third_party/         dipendenze forkate e vendorizzate
docs/                piano e documentazione
_input/              materiale di test locale, gitignored
```

## Build locale

Prerequisiti:

- Flutter 3.50.1 (stable)
- JDK 21
- Android SDK 36
- NDK `29.0.14206865`
- CMake `3.22.1`

Comandi:

```bash
flutter pub get
flutter analyze --no-fatal-infos
flutter build apk --debug
```

Su Windows, con il SDK portabile del progetto:

```powershell
$env:JAVA_HOME = 'C:\Program Files\Java\jdk-21'
.\.tools\flutter\bin\flutter.bat pub get
.\.tools\flutter\bin\flutter.bat build apk --debug
```

L'APK debug viene installato sul dispositivo di test con ADB. Il pacchetto è
`dev.stickeratelier.app`; l'authority del provider è
`dev.stickeratelier.app.stickercontentprovider`.

## Privacy

L'app è offline: non include il permesso `INTERNET` e non invia dati. La ricerca
dei Google Fonts è opzionale e richiede una chiave passata in build con
`--dart-define=GOOGLE_FONTS_API_KEY=...`; i font bundled funzionano comunque.
Nessun dato personale va committato: `_input/` è gitignored.

## Licenza

GPL-3.0. Il progetto deriva da `lolocomotive/stickers` (GPL-3.0) e mantiene le
attribuzioni originali. Le dipendenze vendorizzate in `third_party/` mantengono
le rispettive licenze.

StickerAtelier non è affiliato, associato o approvato da WhatsApp/Meta.
"WhatsApp" è un marchio dei rispettivi proprietari.
