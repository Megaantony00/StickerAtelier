# StickerAtelier — BUGFIXES

Legenda stato: `da verificare`, `osservato`, `corretto`, `verificato`.
Prima di modificare UI, navigazione, scroll, permessi, salvataggi o release, leggere
questo file e controllare le voci `da verificare`.

## Bug noti

### BUG-001 — Pack animato `.wastickers` importato come statico

- Stato: **verificato**
- Test: `ADV-1.zip` importato sul tablet → 29 sticker animati, pack
  `animated=true`; export e validazione OK.
- Sintomo: `ADV-1.zip` contiene 29 WebP animati 512×512; l'import upstream imposta
  `animated=false` perché il formato `.wastickers` non dichiara il tipo.
- Causa: `lib/src/data/load_store.dart`, branch `case "wastickers"` con `false`
  hardcoded.
- Correzione proposta: probe degli header WebP (`ANIM`/`ANMF`, flag VP8X) e
  classificazione del pack; rifiuto dei pack misti.
- File: `lib/src/data/load_store.dart`, futuro `packages/pack_core`.
- Regressione: importare `ADV-1` e verificare `animated=true`, 29 sticker;
  importare `Sborrify` e verificare `animated=false`, 3 sticker.
- Non chiudere senza test esplicito.

### BUG-002 — Export con titoli uguali sovrascrive lo zip

- Stato: **verificato**
- Test: esportati due pack `ADV` come `ADV_adv_0781a6b8cd60.zip` e
  `ADV_pack_1776967835948.zip`, entrambi validi.
- Sintomo: due pack chiamati `ADV` esportati con lo stesso nome file nella cache;
  il secondo può sovrascrivere il primo.
- Causa: `exportPack` usa `${pack.title}.zip` in `lib/src/data/load_store.dart`.
- Correzione proposta: suffisso univoco basato su `id`/`identifier` o timestamp.
- Regressione: esportare due pack con lo stesso titolo e verificare due file
  distinti, entrambi validi.

### BUG-003 — Sticker statico oltre 100 KB rifiutato

- Stato: **da verificare**
- Riferimento: upstream issue #20.
- Sintomo: un pack con sticker statico >100 KB non viene aggiunto a WhatsApp.
- Correzione proposta: validazione e compressione con quality loop.
- File: editor/validation; test con il sample WhatsApp
  `STK-20261111-WA0002.webp` (120544 byte).
- Regressione: il pack con quello sticker viene bloccato o compresso; non deve
  essere inviato così com'è.

### BUG-004 — Provider non trovato su custom ROM

- Stato: **da verificare**
- Riferimento: upstream issue #15.
- Correzione proposta: verifica authority/package visibility e messaggio d'errore
  utile.
- Regressione: test su custom ROM o dispositivo con provider non risolto.

### BUG-005 — Errori di aggiunta pack non mostrati

- Stato: **da verificare**
- Riferimento: upstream issue #39.
- Correzione proposta: mappare `validation_error` e mostrare un messaggio chiaro.
- Regressione: simulare un errore e verificare la UI.

### BUG-006 — Preview/aggiunta video oltre 10 s fallisce

- Stato: **da verificare**
- Riferimento: upstream issue #22 e #40.
- Correzione proposta: trim/validazione della durata prima dell'export.
- Regressione: video da 10 s e 10,5 s; il secondo deve essere rifiutato con
  messaggio.

## Build e setup

### BUG-007 — `lib/src/api_keys.dart` mancante blocca analyze/build

- Stato: **verificato**
- Sintomo: `Target of URI doesn't exist: package:stickers/src/api_keys.dart`.
- Causa: il file è gitignored e non esiste nel fork.
- Correzione: rimosso l'import e usato
  `const String fontsKey = String.fromEnvironment('GOOGLE_FONTS_API_KEY');`.
- File: `lib/src/fonts_api/google_fonts.dart`.
- Regressione: `flutter analyze` e build debug/release senza il file.

### BUG-008 — Gli example vendorizzati rompono `flutter analyze`

- Stato: **verificato**
- Sintomo: centinaia di errori in `third_party/**/example`.
- Causa: gli example delle dipendenze sono dentro il progetto e vengono
  analizzati.
- Correzione: rimossi gli example e `.github` dei pacchetti vendorizzati;
  aggiunti `third_party/**` e `.tools/**` agli exclude di
  `analysis_options.yaml`.
- File: `analysis_options.yaml`, `third_party/**`.
- Regressione: `flutter analyze --no-fatal-infos` senza errori.

### BUG-009 — SDK constraint e path dependency incompatibili

- Stato: **verificato**
- Sintomo: le dipendenze forkate dichiaravano `sdk <3.0.0` e puntavano a git
  URL mobili.
- Correzione: vendorizzate in `third_party/`, SDK aggiornato a `<4.0.0`, path
  dependency locali per `image_editor`/`image_editor_common`.
- File: `pubspec.yaml`, `third_party/**/pubspec.yaml`.
- Regressione: `flutter pub get`, build debug e release.

### BUG-010 — Flutter 3.50 richiede Gradle 9.3.1/AGP 9, l'app usa Gradle 8.13/AGP 8.13

- Stato: **verificato**
- Sintomo: `flutter build apk` fallisce con "Gradle version 8.13.0 is lower
  than Flutter's minimum supported version of 9.3.1"; con
  `--android-skip-build-dependency-validation` fallisce su
  `ApplicationExtension.getDefaultConfig()`.
- Causa: mismatch tra Flutter 3.50.1 e la toolchain Android upstream
  (Gradle 8.13, AGP 8.13, Kotlin 2.1.20).
- Correzione: pin Flutter 3.38.10 (Dart 3.10.9), Gradle 8.14, compatibile con
  la toolchain upstream; CI aggiornata.
- File: `README.md`, `.github/workflows/ci.yml`, `docs/PIANO.md`,
  `android/gradle/wrapper/gradle-wrapper.properties`.
- Regressione: `flutter build apk --debug` e `--release` verdi.

### BUG-011 — Build debug fallisce senza `key.properties`

- Stato: **verificato**
- Sintomo: `new File(null)` nella configurazione `signingConfigs.release`; la
  build debug valuta comunque il blocco release.
- Causa: `android/app/build.gradle` crea sempre la signing config release,
  anche senza `android/key.properties`.
- Correzione: signing config release creata solo se `key.properties` esiste;
  altrimenti la build release usa la chiave debug.
- File: `android/app/build.gradle`.
- Regressione: `flutter build apk --debug` e `--release` senza
  `key.properties`.

### BUG-012 — Permessi di rete reintrodotti dai plugin

- Stato: **verificato su release; debug include INTERNET per il tooling Flutter**
- Sintomo: l'APK merged contiene `INTERNET` e `ACCESS_NETWORK_STATE` anche dopo
  la rimozione dal manifest dell'app.
- Causa: i manifest dei plugin e il manifest `src/debug` di Flutter aggiungono
  i permessi durante il merge.
- Correzione: `tools:node="remove"` nel manifest dell'app per entrambi i
  permessi. La build release non li contiene; la debug li mantiene per hot
  reload/VM service.
- File: `android/app/src/main/AndroidManifest.xml`.
- Regressione: `aapt2 dump badging` della release non mostra permessi di rete.

### BUG-013 — `minSdk` effettivo 24 invece di 26

- Stato: **verificato**
- Sintomo: l'APK dichiara `minSdk=24` nonostante
  `flutter.minSdkVersion=26`.
- Causa: il valore `flutter.minSdkVersion` viene sovrascritto dalla toolchain
  Flutter 3.38.
- Correzione: `minSdkVersion 26` esplicito in `android/app/build.gradle`.
- File: `android/app/build.gradle`.
- Regressione: l'APK dichiara `minSdk=26` (verificato debug e release).

### BUG-014 — Pack esportato senza tray icon

- Stato: **verificato**
- Test: `ADV-2.zip` importato senza tray → tray 96×96 generato (17.803 byte);
  export e validazione OK.
- Sintomo: `ADV-2.zip` (export dell'app) non contiene il tray; la validazione
  restituisce `pack.trayMissing`.
- Causa: `exportPack` copia il tray solo se `pack.trayIcon != null`; un pack
  senza tray viene esportato comunque.
- Correzione proposta: generare un tray 96×96 dal primo sticker o chiedere una
  scelta prima dell'export/import; validare prima di esportare.
- File: `lib/src/data/load_store.dart`, `packages/pack_core`.
- Regressione: importare `ADV-2` e verificare tray generato oppure errore
  azionabile.

### Verifica WhatsApp su telefono — 2026-11-29

- Pack demo generico `Demo Pack` (3 sticker statici, nomi non dell'utente)
  importato sul telefono.
- Aggiunto a WhatsApp tramite il provider dell'app; comparso nel pannello
  sticker e verificato in “Gestisci”.
- Sticker inviato e consegnato al contatto concordato.
- La schermata biometrica è stata lasciata all'utente, senza tap o bypass.
- Release 0.1.0 (versionCode 2001) reinstallata sul telefono; nessun permesso
  di rete.

### Verifica integrazione tablet — 2026-11-29

- Import da file picker sul tablet: `Sborrify.zip` (3 statici),
  `ADV-1.zip` (29 animati), `ADV-2.zip` (12 statici).
- `ADV-2` non aveva tray: generato automaticamente 96×96 (17.803 byte).
- Export dei tre pack: file univoci, riaperti con `pack_core`, validazione OK
  (`Sborrify` 3 statici, `ADV-1` 29 animati, `ADV-2` 12 statici).
- Verifica eseguita con build debug tramite `run-as` per prelevare gli zip
  generati; i dati restano nell'app.

### Verifica build — 2026-11-29

- Toolchain: Flutter 3.38.10, Dart 3.10.9, Gradle 8.14, AGP 8.13.0,
  Kotlin 2.1.20, JDK 21, NDK 29.0.14206865, CMake 3.22.1.
- `flutter build apk --debug`: **ok**, `app-debug.apk` 160.7 MB.
- `flutter build apk --release`: **ok**, `app-release.apk` 56.7 MB.
- `flutter build apk --release --split-per-abi`: armeabi-v7a 20.1 MB,
  arm64-v8a 22.0 MB, x86_64 23.6 MB.
- Release: `minSdk=26`, `targetSdk=36`, **nessun permesso INTERNET o
  ACCESS_NETWORK_STATE**, provider
  `dev.stickeratelier.app.stickercontentprovider`.
- Installata e avviata sul tablet Android 16 senza crash; UI "My sticker
  packs" visibile.
- La release è firmata con la chiave debug perché `key.properties` non è
  ancora configurato: serve una chiave release prima della distribuzione.

## Limitazioni note (non bug)

- Import diretto dai provider di app terze: impossibile senza root
  (`com.whatsapp.sticker.READ` è `signature`).
- `.was`/Lottie e sticker audio: non supportati dal contratto terze parti;
  fuori MVP.
- Telegram e iOS: fuori MVP.
