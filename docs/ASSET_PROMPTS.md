# Prompt per asset grafici

Regola: generare prima l'icona, sceglierne una, poi usarla come reference per
tutte le immagini orizzontali. Stesso stile, palette, luce e soggetto.

## 1. Icona app (master 1024×1024)

```text
Design a premium Android app icon for "StickerAtelier", an offline studio for
creating WhatsApp sticker packs. Square 1024x1024 master, full-bleed background,
no rounded-corner mask baked in, no text, no letters, no logos.

Concept: a small stack of three thick, rounded sticker cards with clean white
die-cut borders, slightly rotated and overlapping. The top sticker is peeled at
one corner and shows a simple, friendly star-face mascot (two dot eyes and a
small smile). A tiny coral sparkle and a subtle teal paint stroke suggest a
creative atelier without looking like a art-supply store. Keep the silhouette
bold and readable at 48x48.

Style: modern flat vector with soft clay-like depth, gentle gradients, crisp
edges, subtle inner shadow and a soft drop shadow. Not photorealistic, not
3D render, no glossy plastic, no clutter.

Palette: deep indigo #1F1B4B background, off-white #F7F5FF sticker borders,
teal #2EC4B6, coral #FF6B6B, warm yellow #FFD166. High contrast, cheerful but
premium.

Composition: centered, subject inside the central 66% safe zone, generous
padding, balanced negative space, no crop of the main shape. The icon must work
as an Android adaptive icon foreground: keep the mascot and sticker stack inside
the safe zone, with the indigo background extending to all edges.

Negative: no text, no letters, no numbers, no WhatsApp logo, no Meta logo, no
green WhatsApp branding, no real sticker packs, no human faces, no photographs,
no mockup frame, no device, no watermark, no signature.
```

Varianti utili dallo stesso master:

- **Foreground adattivo**: stessa composizione su sfondo trasparente, soggetto
  dentro il 66% centrale, 1024×1024 PNG.
- **Monocromatico**: stessa silhouette in bianco puro su trasparente, per
  notifiche/tema Material You.
- **Tray 96×96**: riduzione leggibile dell'icona, senza dettagli sottili.

## 2. Serie orizzontale per README/demo

Usare l'icona scelta come reference image. Generare in serie, non una alla
volta con prompt diversi: stesso seed/stile, stessa palette, stessa luce.

### 2a. Hero 16:9 (1600×900)

```text
Using the attached StickerAtelier icon as the exact style reference, create a
16:9 horizontal hero image for a GitHub README. Same flat-vector clay style,
same palette (deep indigo #1F1B4B, teal #2EC4B6, coral #FF6B6B, warm yellow
#FFD166, off-white #F7F5FF), same soft shadows and clean edges.

Scene: the app icon's sticker stack sits on the left third, slightly above an
abstract indigo surface, with a few blank sticker cards fanned out behind it. A
subtle teal paint stroke and coral sparkle frame the composition on the left.
Leave clean negative space on the right two-thirds for a headline and body text
added later in HTML; do not bake any text into the image.

No device mockup, no WhatsApp or Meta logos, no green branding, no text, no
letters, no real sticker packs, no people, no watermark.
```

### 2b. Import/export 16:9 (1600×900)

```text
Using the attached StickerAtelier icon as the exact style reference, create a
16:9 horizontal illustration about importing and exporting sticker packs. Same
flat-vector clay style, palette, lighting and soft shadows.

Scene: a clean abstract phone silhouette in the center (generic, no brand), with
blank sticker cards and a zip-folder flowing into it from the left and blank
sticker sheets flowing out to the right. Use simple rounded arrows in teal and
coral. The icon's star-face mascot peeks from behind the phone. Keep the left
and right edges uncluttered for UI labels added later in HTML.

No text, no letters, no numbers, no WhatsApp or Meta logos, no green branding,
no real pack names, no personal photos, no watermark.
```

### 2c. Editor statico 16:9 (1600×900)

```text
Using the attached StickerAtelier icon as the exact style reference, create a
16:9 horizontal illustration about editing a static sticker. Same flat-vector
clay style, palette, lighting and soft shadows.

Scene: a single blank rounded sticker card on a transparent checkerboard canvas,
with minimal crop handles, a rotation handle and three small color swatches in
teal, coral and yellow. The star-face mascot from the icon holds a tiny paint
brush at the edge of the canvas. Clean composition, generous negative space,
no UI chrome that looks like a real app screenshot.

No text, no letters, no numbers, no WhatsApp or Meta logos, no green branding,
no real sticker packs, no people, no watermark.
```

### 2d. Feature graphic 1024×500 (opzionale)

```text
Using the attached StickerAtelier icon as the exact style reference, create a
1024x500 horizontal banner. Same flat-vector clay style, palette, lighting and
soft shadows. Center the icon's sticker stack slightly right of center, with a
teal paint sweep and coral sparkle on the left. Leave the left 40% clean for a
title added later. No text, no letters, no WhatsApp or Meta logos, no green
branding, no real sticker packs, no people, no watermark.
```

## 3. Regole di coerenza

- Generare prima l'icona e congelarla; usare sempre lo stesso file come
  reference per le immagini successive.
- Non cambiare palette, stile, luce o prospettiva tra un'immagine e l'altra.
- Niente testo nelle immagini: i titoli vanno aggiunti in HTML/Markdown, così
  restano traducibili e accessibili.
- Niente loghi WhatsApp/Meta, niente verde WhatsApp, niente nomi di pack reali.
- Le immagini demo usano solo "Demo Pack" o nomi fittizi.
- Esportare PNG/WebP ottimizzati; per il README preferire 1600×900.

## 4. Hero orizzontale per GitHub (basato sull'icona scelta)

Prompt da usare allegando l'icona StickerAtelier (quella con lo sticker a stella
sorridente su sfondo indaco):

```text
Use the attached StickerAtelier icon as the exact style reference. Create a
1600x900 horizontal hero image for the GitHub README. Match the icon's premium
flat-vector clay style, palette, soft shadows and rounded sticker shapes.

Scene: the icon's stacked sticker cards with the smiling star sit on the left
third, slightly above an abstract deep-indigo surface. A coral sparkle and a
teal paint brush stroke frame the left side. Keep the right two-thirds clean and
uncluttered for a headline and body text added later in HTML. No text, no
letters, no numbers.

Palette: deep indigo #1F1B4B, off-white #F7F5FF, teal #2EC4B6, coral #FF6B6B,
warm yellow #FFD166. High contrast, cheerful but premium.

No device mockup, no WhatsApp or Meta logos, no green branding, no real sticker
packs, no people, no watermark. Wide 16:9 composition with generous negative
space.
```
