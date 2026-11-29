# Changelog

## 0.2.0 — 2026-11-29

- Added the internal updater with configurable GitHub Releases/JSON manifest,
  cumulative changelog, SHA-256 verification and confirmed installation.
- Added multi-select import from the WhatsApp sticker folder, with static and
  animated files split into separate packs.
- Added automatic normalization of static stickers (512×512, ≤100 KB,
  aspect-ratio preserving, 96×96 tray).
- Animated packs are now read-only: frames are never edited or re-encoded.
- Fixed WhatsApp rejection of animated packs caused by provider filenames
  longer than 128 characters.
- Added Italian localization and system-language fallback to English.
- Added the new StickerAtelier launcher and adaptive icon.
- Added tests for the updater, localization, WhatsApp import and animated-pack
  read-only behavior.

## 0.1.0

- Initial fork, rebrand and Phase 0 foundation.
