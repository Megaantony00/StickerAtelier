# Changelog

## 0.2.1 — 2026-11-30

- Updater: reuse a completed download instead of fetching it again, and replace
  the cached APK when a newer update is downloaded.

## 0.2.0 — 2026-11-29

- Added the internal updater with configurable GitHub Releases/JSON manifest,
  cumulative changelog, SHA-256 verification and confirmed installation.
- Expanded import: app packs, `.zip`/`.wastickers`, the `.enc` pack files in the
  WhatsApp folder and whole folders of WebP stickers. Packs with more than 30
  stickers are split automatically.
- Added multi-pack selection by long-pressing a pack and dragging over the
  others, with select-all and batch delete.
- Added automatic normalization of static stickers (512×512, ≤100 KB,
  aspect-ratio preserving, 96×96 tray).
- Added text background colors and starting a new sticker from an existing one.
- Animated packs are now read-only: frames are never edited or re-encoded.
- Fixed WhatsApp rejection of animated packs caused by provider filenames
  longer than 128 characters.
- Added Italian localization, system-language fallback to English and a System
  option in the language picker.
- Added the new StickerAtelier launcher and adaptive icon.
- Added tests for the updater, localization, WhatsApp import, ZIP/`.enc`
  archives and animated-pack read-only behavior.

## 0.1.0

- Initial fork, rebrand and Phase 0 foundation.
