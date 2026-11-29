# StickerAtelier

Studio offline per sticker pack WhatsApp su Android. Fork GPLv3 di
[lolocomotive/stickers](https://github.com/lolocomotive/stickers), in sviluppo.

- Android 8+ (`minSdk 26`), target SDK 36
- Flutter per la UI, Kotlin/NDK per la pipeline media
- Distribuzione solo GitHub
- Nessuna pubblicità, nessun account, nessuna telemetria
- Editor statico, import/export, import dalla cartella WhatsApp
- Compressione automatica degli statici: 512×512, ≤100 KB, tray 96×96
- Pack animati in sola lettura (pass-through, nessuna modifica ai frame)
- Interfaccia inglese e italiano; all'avvio usa la lingua di sistema con
  fallback all'inglese

## Stato

Fase 0 completata: fork, rebrand, dipendenze vendorizzate, CI, build debug e
release verdi, installazione e avvio sul tablet. `pack_core` ha modelli,
validazione, probe WebP e codec `.wastickers`/ZIP con 37 test. Import/export
integrati e verificati sul tablet con i pack reali, inclusa la generazione
automatica del tray quando manca. Il provider è stato verificato anche su
WhatsApp: un pack demo generico è stato aggiunto e uno sticker è stato inviato.

Sono stati aggiunti l'import multi-selezione dalla cartella WhatsApp (statici e
animati separati in due pack), la normalizzazione automatica degli sticker
statici prima dell'invio e il blocco dell'editing dei pack animati. La suite
dell'app ha 7 test (traduzioni, import WhatsApp e blocco editing animati);
`pack_core` ne ha 37. Prossimo passo: test di un pack animato su WhatsApp,
rifinitura UI/editor e auto-updater interno. Il piano completo è in
[`docs/PIANO.md`](docs/PIANO.md); i bug noti e le regressioni sono in
[`BUGFIXES.md`](BUGFIXES.md).

## Struttura

```
lib/                 app Flutter
android/             integrazione Android e provider WhatsApp
packages/pack_core/  core portabile (in sviluppo)
third_party/         dipendenze forkate e vendorizzate
docs/                piano e documentazione
_input/              materiale di test locale, gitignored
```

## Build locale

Prerequisiti:

- Flutter 3.38.10 (stable)
- JDK 21
- Android SDK 36
- NDK `29.0.14206865`
- CMake `3.22.1`

Comandi:

```bash
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter build apk --debug
flutter build apk --release
```

Test del core portabile:

```bash
cd packages/pack_core
dart pub get
dart test
```

Su Windows, con il SDK portabile del progetto:

```powershell
$env:JAVA_HOME = 'C:\Program Files\Java\jdk-21'
.\.tools\flutter-3.38\flutter\bin\flutter.bat pub get
.\.tools\flutter-3.38\flutter\bin\flutter.bat build apk --debug
```

Oppure:

```powershell
.\scripts\build.ps1
```

L'APK release universale pesa circa 60 MB perché contiene le librerie native
per tutte le ABI. Con `--split-per-abi` si ottengono circa 20-24 MB per ABI:

```powershell
.\scripts\build.ps1
.\tools\flutter-3.38\flutter\bin\flutter.bat build apk --release --split-per-abi
```

L'APK debug viene installato sul dispositivo di test con ADB. Il pacchetto è
`dev.stickeratelier.app`; l'authority del provider è
`dev.stickeratelier.app.stickercontentprovider`.

## Privacy

La build **release** non include `INTERNET` né `ACCESS_NETWORK_STATE` e non
invia dati. La build **debug** include `INTERNET` perché serve al tooling
Flutter (hot reload/VM service). La ricerca dei Google Fonts è opzionale e
richiede una chiave passata in build con
`--dart-define=GOOGLE_FONTS_API_KEY=...`; i font bundled funzionano comunque.
Nessun dato personale va committato: `_input/` è gitignored.

L'auto-updater interno è pianificato ma non ancora implementato. Quando verrà
aggiunto, userà un manifest GitHub Releases configurabile, mostrerà changelog e
richiederà conferma prima dell'installazione; sarà l'unico caso in cui la
release userà la rete, con consenso esplicito.

## Asset grafici

L'icona è ancora quella upstream. I prompt per generare l'icona definitiva e
le immagini orizzontali coerenti per README e demo sono in
[`docs/ASSET_PROMPTS.md`](docs/ASSET_PROMPTS.md): prima si sceglie l'icona, poi
la si usa come reference per tutte le altre immagini.

## Licenza

GPL-3.0. Il progetto deriva da `lolocomotive/stickers` (GPL-3.0) e mantiene le
attribuzioni originali. Le dipendenze vendorizzate in `third_party/` mantengono
le rispettive licenze.

StickerAtelier non è affiliato, associato o approvato da WhatsApp/Meta.
"WhatsApp" è un marchio dei rispettivi proprietari.
