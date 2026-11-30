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

- Stato: **verificato**
- Riferimento: upstream issue #20.
- Sintomo: un pack con sticker statico >100 KB non viene aggiunto a WhatsApp.
- Correzione: `StickerPack.normalizeStaticStickers()` ricodifica gli statici
  con quality loop (80/60/40/20/10) e li porta a 512×512, preservando le
  proporzioni e centrando su tela trasparente. Viene eseguita su import e prima
  dell'invio; i pack animati sono esclusi.
- File: `lib/src/data/sticker_pack.dart`, `lib/src/data/load_store.dart`,
  `lib/src/data/pack_bridge.dart`.
- Regressione: importato un pack con 3 copie di
  `STK-20261111-WA0002.webp` (120.544 byte). Dopo l'import i file sono
  512×512 e 8.046 byte ciascuno, quindi sotto il limite di 100 KB.

### BUG-004 — Provider non trovato su custom ROM

- Stato: **da verificare (nessun custom ROM disponibile)**
- Riferimento: upstream issue #15.
- Correzione: aggiunto il riconoscimento degli errori di provider/authority e
  un messaggio localizzato che chiede di verificare WhatsApp installato e
  aggiornato.
- File: `lib/src/data/whatsapp_error.dart`, `lib/src/util.dart`.
- Regressione: test unitario di classificazione; manca il test su un custom
  ROM reale.

### BUG-005 — Errori di aggiunta pack non mostrati

- Stato: **corretto, verificato con test unitario**
- Riferimento: upstream issue #39.
- Correzione: gli errori `handleStickerPackPreviewResult/failed`,
  `validation_error` e `invalid pack` vengono mappati su un messaggio
  localizzato che spiega i limiti WhatsApp (3-30 sticker, 512×512, dimensioni,
  tray). Gli errori di provider hanno un messaggio separato.
- File: `lib/src/data/whatsapp_error.dart`, `lib/src/util.dart`,
  `lib/l10n/app_en.arb`, `lib/l10n/app_it.arb`.
- Regressione: `test/whatsapp_error_test.dart`; non è stato forzato un rifiuto
  reale da WhatsApp sul dispositivo.

### BUG-006 — Preview/aggiunta video oltre 10 s fallisce

- Stato: **obsoleto**
- Riferimento: upstream issue #22 e #40.
- Nota: l'aggiunta di video ai pack animati è bloccata dal pass-through; la
  route `/crop_video` non è più raggiungibile dalla UI. Il codice video resta
  nel fork ma non fa parte del flusso di creazione sticker.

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

### BUG-015 — Salvataggio pack fallisce se manca la cartella `packs`

- Stato: **verificato**
- Sintomo: `PathNotFoundException` scrivendo `packs.json` quando `packsDir` non
  esiste ancora; emerso nei test dell'import WhatsApp con zero pack validi.
- Causa: `savePacks` non creava la directory di destinazione e
  `importWhatsAppStickerFiles` salvava anche quando non aveva importato nulla.
- Correzione: `savePacks` crea la directory padre; l'import salva solo se ha
  almeno un pack valido.
- File: `lib/src/data/load_store.dart`,
  `lib/src/data/whatsapp_stickers_importer.dart`.
- Regressione: `flutter test` (4 test import WhatsApp) verde.

### BUG-016 — WhatsApp rifiuta i pack animati con `handleStickerPackPreviewResult/failed`

- Stato: **verificato**
- Sintomo: WhatsApp apriva la schermata di anteprima ma rifiutava il pack
  animato con `handleStickerPackPreviewResult/failed`; i pack statici
  funzionavano.
- Causa: il plugin vendorizzato `whatsapp_stickers_plus` salvava nel manifest
  del provider i percorsi assoluti dei file, appiattiti con `mzn_fd_`. Il nome
  risultante per il tray e per gli sticker superava il limite di 128 caratteri
  accettato da WhatsApp. Il pack statico stava sotto il limite (tray 120
  caratteri), quelli animati no (tray 129-131, sticker 137).
- Correzione: il manifest del provider usa ora i soli nomi file
  (`tray.png`, `sticker_0.webp`, ...); provider e loader li risolvono in
  `app_flutter/packs/<identifier>/<file>`. Aggiunta la migrazione dei vecchi
  percorsi `mzn_fd_`. Aggiunta anche la colonna
  `sticker_accessibility_text` al contratto del provider.
- File: `third_party/whatsapp_stickers_plus/android/.../ConfigFileManager.java`,
  `StickerContentProvider.java`, `StickerPackLoader.java`.
- Regressione: importato `Demo Pack Animated 3` (3 sticker animati 512×512,
  12 frame, 1,2 s), aggiunto a WhatsApp, preview animata, sticker inviato e
  **Consegnato**. Verificato anche il pack statico `Demo Pack`.

### BUG-017 - Pack WhatsApp `.zip`/`.enc` e cartelle non importabili

- Stato: **verificato**
- Sintomo: `STK_PK-20260416-WA0122.zip` mostrava “Impossibile importare il
  pack”; i file `.enc` nella stessa cartella non erano selezionabili/importabili;
  una cartella estratta (la prima voce di `WhatsApp Sticker Packs`) non poteva
  essere scelta come pack completo.
- Causa: l'import accettava solo il formato pack dell'app. Inoltre la cartella
  temporanea dell'archivio veniva cancellata prima che la copia degli sticker
  finisse (Future non awaited) e `mediaCacheDir` non veniva creata.
- Correzione: `importAnyPack()` tenta il pack StickerAtelier e poi un archivio
  ZIP; `importStickerArchive()` estrae i `.webp` e li importa con lo stesso
  flusso WhatsApp (split automatico oltre 30). I `.enc` sono ZIP e passano dallo
  stesso percorso; gli archivi selezionati dal picker WhatsApp ora usano
  `importAnyPack`. Aggiunta l'opzione **Cartella intera** con SAF tree picker,
  che elenca i `.webp` della cartella scelta. Corretti `await` e creazione della
  cache.
- File: `lib/src/data/whatsapp_stickers_importer.dart`,
  `lib/src/data/whatsapp_picker.dart`, `lib/src/pages/sticker_packs_page.dart`,
  `lib/src/app.dart`, `android/.../MainActivity.kt`, `lib/l10n/app_en.arb`,
  `lib/l10n/app_it.arb`, `pubspec.yaml`.
- Regressione: import reale sul telefono di `wa-pack.zip` (30 animati),
  della cartella `STK_PK-20260416-WA0122` (30 animati) e dei `.enc`
  `STK_PK-20260321-WA0071` (10 statici) e `STK_PK-20260321-WA0072`
  (20 animati). Il prefisso temporaneo `sticker_<id>_` dei file copiati dal
  picker viene rimosso dal titolo. Test unitari: archivio `.enc` sintetico e
  split di 31 sticker in due pack.

### Verifica automatica - 2026-11-29

- `flutter analyze --no-fatal-infos`: 0 errori, 11 info preesistenti.
- `flutter test`: 29 test verdi (parità ARB EN/IT, locale IT generata, import
  statici, separazione statici/animati, split oltre 30 sticker, archivio
  `.enc`, suffisso localizzato degli archivi animati, file invalidi, dimensioni
  errate, blocco editing animati con preview sola lettura, confronto versioni,
  parsing manifest GitHub/custom/singola release, download, riuso della cache,
  sostituzione della cache vecchia, cache corrotta, checksum errato, verifica
  SHA-256 con server HTTP locale, classificazione errori WhatsApp, locale di
  sistema, lista release vuota e serializzazione sfondo testo).
- `packages/pack_core`: 37 test verdi (inclusi 5 test geometrici sul fit
  512×512 senza distorsione).
- `flutter build apk --release --split-per-abi`: ok; armeabi-v7a 20.6 MB,
  arm64-v8a 22.5 MB, x86_64 24.1 MB. La release include `INTERNET` e
  `REQUEST_INSTALL_PACKAGES` per l'updater, non include
  `ACCESS_NETWORK_STATE`; `minSdk=26`, `targetSdk=36`, `versionCode=2002` (split: 2002+offset ABI).
- Non ancora verificati su dispositivo: blocco editing animati, import da
  cartella WhatsApp reale, compressione di uno sticker >100 KB e flusso
  completo di installazione dell'updater con un APK reale.
- Icona launcher e icona adattiva sostituite con l'asset fornito
  (`assets/branding/icon.png`).

### Aggiornamenti interni — 2026-11-29

- Implementato l'updater in `lib/src/updater/`: manifest GitHub Releases API
  o JSON custom, URL configurabile da **Impostazioni → Sorgente aggiornamenti**
  e con `--dart-define=UPDATE_MANIFEST_URL=...`.
- Changelog cumulativo: vengono mostrate tutte le release successive a quella
  installata, non solo l'ultima.
- Download solo su richiesta, verifica SHA-256 (campo `digest` GitHub,
  `sha256` custom o asset `SHA256SUMS.txt`/`checksums.txt`), poi conferma
  esplicita e installer Android tramite FileProvider. Nessuna installazione
  silenziosa.
- Aggiunti `INTERNET` e `REQUEST_INSTALL_PACKAGES` alla release; rimosso
  `ACCESS_NETWORK_STATE`. Aggiunto provider
  `dev.stickeratelier.app.fileprovider`.
- Test: parsing GitHub/custom, confronto versioni, selezione ABI, download e
  checksum con server HTTP locale.
- Verificato sul telefono il flusso completo 0.1.0 (APK di test con la stessa
  firma release) → 0.2.0: download, SHA-256, prompt Google Play Protect e
  installazione riuscita (versionCode 4002, versionName 0.2.0).
- Esempio manifest: `docs/update-manifest.example.json`.

### Cache aggiornamenti — 2026-11-30

- L'APK dell'aggiornamento viene salvato come
  `updates/update_<versione>_<asset>.apk`; se il file esiste ed è integro
  (dimensione e SHA-256) non viene riscaricato, anche chiudendo il dialog o
  rimandando l'installazione.
- Il download scrive su `.part` e rinomina solo dopo la verifica; una cache
  corrotta viene eliminata e riscaricata.
- Quando si scarica una versione nuova, gli altri APK nella cartella `updates`
  vengono rimossi: resta solo l'aggiornamento richiesto.
- Test: 3 casi in `test/update_service_test.dart` (riuso, sostituzione della
  cache vecchia, cache corrotta).
- Verificato sul tablet con 0.2.1 release e un manifest locale 0.2.2: primo
  download con una sola GET dell'APK; annullata l'installazione; al secondo tap
  il prompt compare subito e il log del server resta a una sola GET. Cache
  riusata senza riscaricare.

### Verifica UI, import e updater — 2026-11-29

- Import WhatsApp: il picker nativo apre DocumentsUI direttamente in
  `WhatsApp > Media > WhatsApp Sticker Packs`; verificato sul telefono.
- Lingua: aggiunta l'opzione **Sistema**; su telefono italiano l'app passa a
  italiano. Il default per una installazione nuova è la lingua di sistema, con
  fallback inglese.
- Tema e lingua: i due selettori hanno ora la stessa larghezza fissa (190).
- Updater: una lista release vuota non è più un errore; con 0.2.0 installata e
  nessuna release pubblicata mostra “Hai già l'ultima versione” con icona
  verde.
- GitHub in Impostazioni: il link punta a `Megaantony00/StickerAtelier`; il
  testo sotto è stato ridotto alla sola riga sulla licenza GPL.
- Editor: il pulsante "+" permette di partire dalla galleria oppure da uno
  sticker esistente del pack.
- Libreria: selezione multipla con pressione prolungata su un pack e
  trascinamento sui pack successivi, "Seleziona tutto" ed eliminazione batch;
  rimosso il pulsante di selezione dalla barra accanto alle impostazioni.
  Verificato sul telefono: pressione prolungata + trascinamento seleziona 2
  pack, il tap aggiunge/rimuove un pack e la X esce dalla selezione.
- Import: `.zip`, `.wastickers` e `.enc` (i `.enc` della cartella WhatsApp sono
  ZIP) più import di una cartella intera di `.webp`. Verificato sul telefono
  con i pack reali della cartella WhatsApp.
- Editor statico: colore di sfondo del testo, incluso "Nessuno sfondo".
- Screenshot demo rigenerati con pack generici (stella, cuore, faccina), senza
  contenuti personali.

### Verifica WhatsApp su telefono — 2026-11-29

- Pack demo generico `Demo Pack` (3 sticker statici, nomi non dell'utente)
  importato sul telefono.
- Aggiunto a WhatsApp tramite il provider dell'app; comparso nel pannello
  sticker e verificato in “Gestisci”.
- Sticker inviato e consegnato al contatto concordato.
- Pack demo animato `Demo Pack Animated 3` (3 sticker animati 512×512,
  12 frame, 1,2 s) importato, aggiunto a WhatsApp, anteprima animata
  verificata e sticker inviato e consegnato.
- La schermata biometrica è stata lasciata all'utente, senza tap o bypass.
- Release 0.1.0 (versionCode 2001) reinstallata sul telefono; da questa build
  la release ha `INTERNET` e `REQUEST_INSTALL_PACKAGES` solo per l'updater.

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
- `flutter build apk --debug`: **ok**.
- `flutter build apk --release --split-per-abi`: **ok**; armeabi-v7a 20.6 MB,
  arm64-v8a 22.5 MB, x86_64 24.1 MB.
- Release: `minSdk=26`, `targetSdk=36`, `INTERNET` e
  `REQUEST_INSTALL_PACKAGES` per l'updater, nessun `ACCESS_NETWORK_STATE`,
  provider `dev.stickeratelier.app.stickercontentprovider`.
- Launcher e icona adattiva generate dall'asset fornito.
- La release è firmata con la chiave release locale in `.keys/`; il certificato
  SHA-256 è `ddaa573d30e67ee810fb0fc284dfaa667832e9c1850c38469ce49b447446c548`.

## Limitazioni note (non bug)

- Import diretto dai provider di app terze: impossibile senza root
  (`com.whatsapp.sticker.READ` è `signature`).
- `.was`/Lottie e sticker audio: non supportati dal contratto terze parti;
  fuori MVP.
- Telegram e iOS: fuori MVP.
