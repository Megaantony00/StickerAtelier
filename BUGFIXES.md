# StickerAtelier — BUGFIXES

Legenda stato: `da verificare`, `osservato`, `corretto`, `verificato`.
Prima di modificare UI, navigazione, scroll, permessi, salvataggi o release, leggere
questo file e controllare le voci `da verificare`.

## Bug noti

### BUG-001 — Pack animato `.wastickers` importato come statico

- Stato: **osservato**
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

- Stato: **osservato**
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

- Stato: **corretto, build da verificare**
- Sintomo: `Target of URI doesn't exist: package:stickers/src/api_keys.dart`.
- Causa: il file è gitignored e non esiste nel fork.
- Correzione: rimosso l'import e usato
  `const String fontsKey = String.fromEnvironment('GOOGLE_FONTS_API_KEY');`.
- File: `lib/src/fonts_api/google_fonts.dart`.
- Regressione: `flutter analyze` e build debug senza il file.

### BUG-008 — Gli example vendorizzati rompono `flutter analyze`

- Stato: **corretto, analyze verificato**
- Sintomo: centinaia di errori in `third_party/**/example`.
- Causa: gli example delle dipendenze sono dentro il progetto e vengono
  analizzati.
- Correzione: rimossi gli example e `.github` dei pacchetti vendorizzati;
  aggiunti `third_party/**` e `.tools/**` agli exclude di
  `analysis_options.yaml`.
- File: `analysis_options.yaml`, `third_party/**`.
- Regressione: `flutter analyze --no-fatal-infos` senza errori.

### BUG-009 — SDK constraint e path dependency incompatibili

- Stato: **corretto, build da verificare**
- Sintomo: le dipendenze forkate dichiaravano `sdk <3.0.0` e puntavano a git
  URL mobili.
- Correzione: vendorizzate in `third_party/`, SDK aggiornato a `<4.0.0`, path
  dependency locali per `image_editor`/`image_editor_common`.
- File: `pubspec.yaml`, `third_party/**/pubspec.yaml`.
- Regressione: `flutter pub get` e build debug.

## Limitazioni note (non bug)

- Import diretto dai provider di app terze: impossibile senza root
  (`com.whatsapp.sticker.READ` è `signature`).
- `.was`/Lottie e sticker audio: non supportati dal contratto terze parti;
  fuori MVP.
- Telegram e iOS: fuori MVP.
