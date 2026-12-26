# Changelog

All notable changes to this fork are listed here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). This project uses its own fork version numbers based on upstream Jidoujisho.

## [2.10.0-beta.1] - 2026-12-26 (build 209)

Beta line. Package `app.jidoujisho.zh.beta`, app label `Yukijisho Beta`.

### Added

- Chinese (`中文`, `zh-CN`, `zho`) target language with `dart_jieba` segmentation, bundled `dict.big.txt`, simplified/traditional conversion tables, Chinese sentence handling and Chinese search (including exact pinyin lookup and wildcard search).
- Chinese display settings: script, font and text size. Bundled Noto Sans SC and Noto Sans TC fonts.
- Chinese support in Forvo, YouTube subtitle track selection, TTU Ebook Reader fonts and the default Chinese Anki mapping.
- Per-language data profiles: separate Isar database, dictionary resources, caches, dictionary history and media source settings for `ja-JP`, `zh-CN`, `en-US`. Switching the target language confirms and restarts the app.
- DeepSeek provider in the Reader AI tab, with a provider selector and a separate API key field. ChatGPT remains available.
- `TTS Sentence Audio` enhancement for the Card Creator: speaks the sentence field with Google Translate TTS, splits long text into parts and joins them into one MP3. Button in the Audio Sentence field and registration in the default `ja-JP`, `zh-CN`, `en-US` Anki mappings.
- Winter theme in addition to light and dark themes.
- Tests for the theme and Chinese language/search logic.

### Changed

- App label changed to `Yukijisho` (stable line, package `app.jidoujisho.zh`) and `Yukijisho Beta` (beta line, package `app.jidoujisho.zh.beta`).
- New winter-themed app icon and splash screen resources.
- Theme changes apply live, without an app restart.
- `AppModel` split into `AppTheme`, `AppSettings` and `AppFiles`.
- Hard-coded red accents replaced with theme colors in many screens.

### Fixed

- Chinese Anki cards now get `<ruby>term<rt>reading</rt></ruby>` in the `Furigana` field, so reading (pinyin) shows on the card. Applies to newly created cards; old cards with an empty `Furigana` field must be fixed in Anki or recreated.
- Network media player no longer closes when the app becomes inactive.
- Media notification no longer tries to load a missing thumbnail file.
- Repeated `Isar.close()` no longer crashes the app during shutdown.
- Chinese wildcard search with `?` now matches one character, not one UTF-8 byte.
- YouTube playback fixes in the vendored `youtube_explode_dart` code.

### Known issues

- 16 KB page-size devices are not supported: native libraries use 4 KB alignment.
- APKs are signed with the local Android debug key (`forkDebug`).
- Manual on-device checks were not done for: language profile switching, the DeepSeek dialog and a live request, the TTS button, and creating a new Chinese card and viewing it in AnkiDroid.
- Pinyin lookup is exact and not tone-insensitive; simplified/traditional conversion is character by character.

## [2.9.1-fork.205] - 2026-12-25 (build 205)

Stable fork line before the beta package split. Package `app.jidoujisho.zh`, app label `Yukijisho`.

### Added

- Chinese language support, Chinese settings, fonts, search and Anki mapping.
- Winter theme.
- New winter icon and splash screen.
- `app_theme_test.dart`, `chinese_language_test.dart`, `chinese_search_test.dart`.

### Changed

- `AppModel` refactored into `AppTheme`, `AppSettings`, `AppFiles`.
- App renamed from Jidoujisho to Yukijisho.
- Theme changes apply without restart.

### Fixed

- Network player shutdown on app inactivity.
- Notification artwork handling for missing thumbnails.
- Repeated Isar close on shutdown.
- Chinese wildcard search with `?`.

### Notes

- Earlier builds in this fork line used version codes 20000 to 20500.
- Installable next to the original Jidoujisho because it uses `app.jidoujisho.zh` instead of `app.arianneorpilla.yuuna`.

## Upstream baseline

- [Jidoujisho 2.9.1](https://github.com/arianneorpilla/jidoujisho/releases/tag/2.9.1), commit `cc7e49256bb81a64f6bcabfa2bb9a75920bba293` (`Version bump`).
- Upstream release history: <https://github.com/arianneorpilla/jidoujisho/releases>
