# StickerAtelier — Piano tecnico MVP

Data: 2026-11-28
Stato: Fase 0 completata (2026-11-29); `pack_core` include modelli, validazione,
parser WebP e codec `.wastickers`/zip con 37 test; import/export integrati e
verificati sul tablet (statici, animati, tray mancante); provider verificato su
WhatsApp con un pack demo e invio sticker. Aggiunti import multi-selezione dalla
cartella WhatsApp, normalizzazione automatica degli statici (512×512, ≤100 KB,
tray 96×96) e blocco dell'editing dei pack animati; 7 test app. Prossimo passo:
test di un pack animato su WhatsApp, auto-updater interno e rifinitura UI.

## 0. Decisioni bloccate

- Fork hard di `lolocomotive/stickers` (Flutter, GPL-3.0), non riscrittura.
- Licenza GPL-3.0, codice pubblico su GitHub.
- Android only, `minSdk 26` (Android 8), target 35/36.
- Flutter per la UI; Kotlin per la pipeline media quando serve.
- Solo GitHub Releases: niente Play Store, niente F-Droid.
- UI upstream riusata per l'MVP, polish incrementale.
- Pack statici modificabili; pack animati in **pass-through**.
- Import da file esportati/condivisi dalle app (`.wastickers`, `.stickify`,
  zip) e dalla cartella WhatsApp (sticker singoli).
- **Import dai provider delle altre app: non fattibile** senza root.
  `com.whatsapp.sticker.READ` è un permesso `signature` di WhatsApp; solo
  WhatsApp può leggere i provider delle app sticker. Il piano non lo include.
- Nessun Telegram, nessun iOS, nessun editing animato, nessuna AI/cloud.
- Invio singolo sticker a WhatsApp: v1.1, fuori dall'MVP.

## 1. Perimetro MVP

### Dentro

- Creazione, modifica, rinomina, riordino e cancellazione di pack statici.
- Import/export `.wastickers`, `.stickify`, zip custom e backup proprietario.
- Import di pack condivisi o esportati da altre app tramite share sheet /
  "Apri con".
- Import di sticker singoli dalla cartella pubblica di WhatsApp.
- Pubblicazione su WhatsApp e WhatsApp Business tramite ContentProvider.
- Whitelist check per sapere se un pack è già aggiunto.
- Batch fix: resize 512×512, compressione ≤100 KB, tray 96×96, emoji.
- Animati: import, export, metadati, pubblicazione; nessuna modifica ai frame.
- Backup/restore completo dei pack dell'app.
- Interfaccia IT/EN, tema chiaro/scuro, accessibilità di base.

### Fuori

- Import/clone diretto dai provider di app terze (permesso signature; solo root).
- Telegram e qualsiasi integrazione con bot/backend.
- iOS.
- Editing o creazione di animati (GIF/video → WebP animato).
- Rimozione sfondo, AI, generazione automatica.
- Catalogo pubblico, sincronizzazione cloud, account.
- Play Store/F-Droid.
- Lettura dei pack direttamente dalla sandbox privata di WhatsApp.

## 2. Architettura e moduli

| Modulo | Responsabilità | Note |
|---|---|---|
| `pack_core` | Modello `StickerPack`/`Sticker`, validazione, codec `.wastickers`/zip, parsing header WebP, ID, hash, migrazioni | Dart puro, zero dipendenze Android/Flutter |
| `pack_store` | Repository su disco, scritture atomiche, backup, restore, lock | File system; niente database |
| `importers` | File picker, share/open-with, cartella WhatsApp, immagini singole | Pipeline: copia → valida → move atomico |
| `exporters` | `.wastickers`, zip custom, backup, condivisione file | Usa lo stesso codec del core |
| `publisher` | Interfaccia di pubblicazione; Android oggi, iOS domani | Android: provider + intent + whitelist |
| `media` | Editor statico, encoding WebP, tray, compressione | Kotlin/libwebp dove il Dart non basta |
| `ui` | Libreria pack, dettaglio, import wizard, editor, settings | Flutter, widget adattivi |
| `android` | Manifest, ContentProvider, SAF, share intent filters | Sottile: nessuna logica di business |
| `diagnostics` | Report di validazione, log locali sanitizzati | Nessuna rete |

Regola: `pack_core` non conosce Android né Flutter. Il provider Android legge dal
repository e serve i file; non contiene regole sul formato.

## 3. Modello dati e storage

Layout per pack:

```
packs/<uuid>/
  contents.json     # manifest compatibile WhatsApp
  app.json          # metadati interni: schema, hash, origine, timestamp
  tray.png
  stickers/
    001.webp
    002.webp
```

Campi principali di un pack:

- `id` UUID interno; `identifier` portabile (slug ASCII + suffisso, max 128).
- `name`, `publisher` (max 128), `trayImageFile`.
- `imageDataVersion`: bump a ogni modifica di contenuto.
- `animated`: tutti gli sticker devono essere dello stesso tipo.
- `stickers`: lista ordinata; ogni sticker ha file, SHA-256, dimensioni,
  durata, emoji (max 3), testo di accessibilità.
- `source`: creato, importato da file, da cartella WhatsApp, da share.
- `schemaVersion` per le migrazioni.

Regole:

- Sticker 512×512 esatti; statici ≤100 KB; animati ≤500 KB.
- Pack 3-30 sticker; niente mix statico/animato.
- Tray 96×96, ≤50 KB, statico.
- Nomi file interni generati (`001.webp`), mai quelli della sorgente.
- Scritture atomiche: temp dir → fsync → rename; backup prima delle migrazioni.
- Import zip: protezione zip-slip, limiti su numero file, dimensione totale,
  rapporto di compressione, JSON, symlink; estrazione in temp e validazione.

## 4. Interfacce chiave

Solo quattro, per evitare over-engineering:

- `PackRepository`: CRUD, lista, import/export, backup, migrazioni.
- `PackImporter`: `preview()` e `import()` con progress/cancel.
- `StickerPublisher`: `isAvailable()`, `isAdded(pack)`, `publish(pack)`.
- `MediaEngine`: `probeWebP()`, `encodeStaticWebP()`, `resize/crop`, `makeTray()`.

Le implementazioni iOS future saranno adattatori separati; il core resta uguale.

## 5. Flussi principali

### Creazione pack statico

1. Selezione immagini (photo picker o condivisione rapida).
2. Crop/resize 512×512, sfondo trasparente.
3. Encoding WebP e compressione fino a ≤100 KB.
4. Emoji e testo accessibilità.
5. Tray generato o scelto.
6. Validazione e salvataggio atomico.

### Import da file

1. Rilevamento formato (`.wastickers`, `.stickify`, zip custom, backup).
2. Estrazione in temp con limiti di sicurezza.
3. Normalizzazione manifest e asset.
4. Validazione completa.
5. Conflitti: rinomina, sostituisci o salta.
6. Move atomico nel repository; la sorgente non viene modificata.

### Import da share sheet / "Apri con"

1. L'app riceve un file `.wastickers`, `.stickify` o zip da un'altra app.
2. Copia in temp, rileva il formato, valida.
3. Mostra anteprima e conflitti.
4. Import atomico; la sorgente resta intatta.
5. Se il file è ambiguo, chiede conferma del formato.

### Import dalla cartella WhatsApp

1. L'utente seleziona uno o più `.webp` con il file picker (cartella
   `WhatsApp Stickers`).
2. Parsing header WebP, verifica 512×512 e dedupe dei file non validi.
3. Statici e animati vengono separati in due pack distinti.
4. Creazione pack (minimo 3 sticker per gruppo).
5. Tray automatico dal primo frame del primo sticker.
6. Validazione e salvataggio; gli scarti vengono conteggiati.

### Pubblicazione su WhatsApp

1. Scrittura pack nel repository e aggiornamento `imageDataVersion`.
2. Intent `com.whatsapp.intent.action.ENABLE_STICKER_PACK` con authority,
   identifier e nome.
3. Gestione risultato e mapping errori.
4. Whitelist check su WhatsApp consumer e Business.
5. Se il pack è già aggiunto, l'utente può rimuoverlo solo dalla UI di WhatsApp.

### Animati pass-through

1. Rilevamento reale del tipo file (header WebP, non solo metadata).
2. Copia byte-per-byte, nessun decode/encode dei frame.
3. Validazione: 512×512, ≤500 KB, durata ≤10 s, frame ≥8 ms se leggibili.
4. Modifica consentita solo a metadati, tray, emoji e ordine.
5. Editing frame disabilitato con messaggio chiaro.

## 6. Fasi

Stime da solo, part-time, assumendo l'editor upstream riutilizzabile.
Aggiungere 20-30% di buffer.

| Fase | Durata | Deliverable | Done when |
|---|---|---|---|
| 0. Fork e de-risk | 1-2 settimane | Fork, rebrand, nuovo `applicationId`/authority, CI, dipendenze vendorizzate, licenze | Build release installabile, CI verde, spike SAF/animati documentati |
| 1. Pack core | 2 settimane | Modello, validazione, repository, codec `.wastickers`/zip, fixture | Round-trip import/export, fixture malformate gestite, test core verdi |
| 2. Publish Android | 1 settimana | Provider, intent, whitelist, error mapping | Pack statico e animato aggiunti a WhatsApp, visibili, rimovibili e riaggiungibili |
| 3. Import/export | 2-3 settimane | File picker, share/open-with, cartella WhatsApp via SAF, clone da file, dedupe, backup | Import 30 sticker, sorgente intatta, errori chiari |
| 4. Editor statico e batch | 2 settimane | Editor incapsulato, crop/resize/compressione, tray, emoji, riordino, batch fix | Pack statici ≤100 KB, tray 96×96, undo/redo stabile |
| 5. Animati e release | 1-2 settimane | Probe WebP animato, validazione, editing disabilitato, export, docs, firma, GitHub Release | Pack animato importato/esportato/pubblicato, file invalidi rifiutati, APK firmato |

Totale indicativo: 9-12 settimane part-time, 5-7 full-time.

### Spike di Fase 0

1. **SAF**: accesso a
   `Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Stickers/` su
   Samsung/Pixel/Xiaomi. Se il selettore non arriva lì, serve una fallback.
2. **Animato pass-through**: pack animato importato e aggiunto a WhatsApp senza
   ricodifica, verificando che WhatsApp lo accetti.
3. **Provider di app terze**: verificato sul dispositivo il 2026-11-28.
   `com.whatsapp.sticker.READ` è `signature`; l'import dai provider è
   impossibile per app normali. Feature rimossa dal MVP; resta solo root.

## 7. Test

### Unit (core)

- Validazione: 3/30 sticker, 100/500 KB, 512×512, tray 96×96, emoji max 3,
  nomi ≤128, identifier, mix statico/animato.
- WebP probe: statico/animato, `VP8X`/`ANIM`/`ANMF`, file troncati, dimensioni
  errate, durata e frame minimi.
- Codec: `.wastickers`, `.stickify`, zip custom, round-trip, Unicode, duplicati,
  `contents.json` mancante, file extra, path traversal, zip bomb.
- Repository: atomicità, crash simulation, migrazioni, backup/restore.
- Importers: file/cartella temporanea, share intent, dedupe.
- Publisher: extras intent, parsing whitelist, mapping errori.

### Fixture

- Pack statici e animati validi (3 e 30 sticker).
- Boundary: 100/101 KB, 500/501 KB, 511×512, tray 95×95, mix.
- Zip-slip, JSON malformato, WebP troncato, nomi lunghi, emoji complessi.
- Almeno un `.wastickers`, un `.stickify` e un export custom reali, sanitizzati.

### Integration/instrumentation

- Provider contract: query `/metadata`, `/stickers`, asset, colonne, MIME,
  permessi, authority; con un'app fixture che espone un provider.
- Release build con R8: provider e classi Flutter non rimosse.
- SAF: test manuale + fake `DocumentFile` per la logica.
- Share/Open-with: intent filter, MIME, file da app esterna, conflitti.

### Manuale

- Android 10-15/16, Samsung/Pixel/Xiaomi, WhatsApp stable/beta e Business,
  custom ROM, multi-profilo.
- Aggiunta pack, invio sticker, ricerca emoji, testo accessibilità,
  aggiornamento pack e `imageDataVersion`.
- Import 30×500 KB: memoria, tempo, nessun ANR.
- Cartella WhatsApp con 1/3/30/100+ sticker; permesso SAF dopo riavvio.

### CI

- `flutter analyze`, format check, `flutter test`, build debug/release,
  split per ABI.
- Test licenze/dipendenze; checksum APK; release su tag.
- Nessun permesso INTERNET: l'app resta offline.

## 8. Rischi

| Rischio | Impatto | Mitigazione |
|---|---|---|
| Le app sorgente non esportano/condividono i pack | Import da altre app limitato | Supportare tutti i formati file comuni; guida all'export; share/open-with |
| SAF non accessibile su alcuni OEM | Import cartella fallisce | Test matrice; guida utente; fallback copia in Download |
| Validazione animati incompleta | Pack rifiutato da WhatsApp | Pass-through conservativo; test reali; niente editing |
| 100 KB difficili | Pack statici rifiutati | Preset compressione, preview qualità, test |
| Dipendenze forkate | Build rotta o repo spariti | Vendorizzare in `third_party/`, licenze, CI |
| Cambi contratto WhatsApp | Rotture improvvise | Validator versionato, feature flag, matrice manuale |
| GPL/brand/copyright | Problemi legali | Sorgente pubblico, attribuzione, niente nome/logo WhatsApp, nessun catalogo |
| Data loss / zip malevoli | Dati utente | Scritture atomiche, backup, zip-slip, limiti |
| Scope creep | Ritardo | MVP congelato; v2 per animati editing, Telegram, iOS, AI |

## 9. Ambiente e dispositivi

- PC: Windows, Git 2.45; JDK 21 in `C:\Program Files\Java\jdk-21`;
  Android SDK in `%LOCALAPPDATA%\Android\Sdk` con
  platform-tools, build-tools, platforms, cmdline-tools e licenze.
- Flutter: non presente nel PATH; va installato in `.tools/` (gitignored) o
  aggiunto al PATH. Versione stabile pinnata (3.38.10, Dart 3.10.9).
- Tablet: dispositivo di supporto per UI, build APK, import da file/SAF e test
  del nostro provider con un client finto. Non ha WhatsApp.
- Telefono: serve solo per gli spike di integrazione con WhatsApp; non va
  toccato mentre un'altra sessione lo usa.
- ADB condiviso: sempre `-s <seriale>`, mai `kill-server`, nessun cambio di
  stato sul dispositivo senza conferma.

### Nota di verifica — 2026-11-28

Verificato sul telefono (Android 15, app `de.loicezt.stickers` 1.3.0,
`targetSdk 36`, non debuggable):

- I pack sono in storage interno (`getApplicationDocumentsDirectory`), non
  nella cartella esterna dell'app (vuota).
- Il ContentProvider è `de.loicezt.stickers.stickercontentprovider`.
- `com.whatsapp.sticker.READ` è definito da WhatsApp con `prot=signature`:
  shell e app terze non possono leggerlo. L'import dai provider è fuori MVP.
- `adb backup` non è utilizzabile: Android 12+ esclude i dati delle app
  `targetSdk 31+` non debuggabili. Nessun root disponibile.
- L'export dell'app passa dallo share sheet e salva uno zip in
  `cache/exported_packs` prima della condivisione. L'utente deve scegliere
  "Salva in Download" (o condividerlo); poi il file è prelevabile via ADB.

## 10. Regole di lavoro

- Nessun `git push`, tag o release senza elenco esplicito delle modifiche e
  conferma dell'utente (AGENTS.md §8).
- `_input/` resta locale, gitignored, mai pubblicata.
- Nessun dato personale in commit, log o prompt: sanitizzare prima.
- Nessuna telemetria e nessun permesso INTERNET nell'app.
- GPL-3.0: mantenere attribuzioni e sorgente pubblico.

## 11. Prossimi passi

1. Testare un pack animato generico su WhatsApp: import, aggiunta e invio.
2. Implementare l'auto-updater interno: manifest GitHub configurabile,
   download, verifica hash, changelog e conferma prima dell'installazione.
   Richiede `INTERNET` nella release solo per il controllo aggiornamenti.
3. Rifinire UI e branding: icona, screenshot demo con "Demo Pack" e immagini
   orizzontali coerenti per il README.
4. Ampliare i test: contratto del provider, regressioni UI e build CI release
   con split per ABI.
5. Preparare la chiave di firma release e la prima release GitHub, solo dopo
   conferma esplicita dell'utente.
