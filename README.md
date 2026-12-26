# Yukijisho

<p align="center"><img src="docs/icon.png" alt="Yukijisho icon" width="320"></p>

<p align="center"><a href="https://boosty.to/tougefighter/donate"><img src="https://img.shields.io/badge/%E2%9D%A4%EF%B8%8F%20Donate-Boosty-ff5c5c?style=for-the-badge" alt="Donate via Boosty"></a></p>

**Yukijisho** is an independent, community fork of [Jidoujisho](https://github.com/arianneorpilla/jidoujisho), a full-featured immersion language learning suite for Android. This fork adds Mandarin Chinese support, per-language data profiles, AI provider choice, sentence TTS, Anki reading fixes and other quality-of-life changes.

> **Not official.** Yukijisho is not the official continuation of Jidoujisho. It is not affiliated with or endorsed by the original author (arianneorpilla). All original work and credit belong to the Jidoujisho project and its contributors.

[Русская версия](README_RU.md)

## Contents

- [About](#about)
- [What the app can do](#what-the-app-can-do)
- [What this fork adds](#what-this-fork-adds)
- [Chinese language support](#chinese-language-support)
- [Screenshots](#screenshots)
- [Installation](#installation)
- [Updating](#updating)
- [Building from source](#building-from-source)
- [Compatibility](#compatibility)
- [Known limitations](#known-limitations)
- [Support and contact](#support-and-contact)
- [Credits and upstream](#credits-and-upstream)
- [License](#license)

## About

Yukijisho is an Android app for learning languages by immersion: watching videos, reading books and making flashcards from the words you find. It puts a video player, a reader, a dictionary and Anki card creation in one app. You do not need to switch between separate apps for lookup and card creation.

Yukijisho is a fork of [Jidoujisho](https://github.com/arianneorpilla/jidoujisho). It keeps the original application and its workflow, and adds Chinese support and other features.

Yukijisho is planned as a universal tool for learning any language. The goal is support for all languages over time. Chinese and Japanese are supported now; other languages will be added later. To ask for the language you need sooner, write to [@onetwothrr](https://t.me/onetwothrr) on Telegram.

The current source tree builds **Yukijisho Beta** (version `2.10.0-beta.1`, version code `209`, package `app.jidoujisho.zh.beta`).

## What the app can do

**Player**

- Play local video and audio files, YouTube videos, Jellyfin libraries and direct URLs.
- Load external subtitles in SRT, ASS and SSA formats, or use a transcript.
- Tap or select a word in the subtitles to see its reading and meaning.
- Control playback: speed, subtitle repeat and background play.
- Use YouTube subtitle tracks and search for lyrics.

**Reader**

- Read EPUB and HTMLZ books in the built-in ッツ Ebook Reader.
- Read Mokuro manga sources.
- Connect text hookers over WebSocket to get text from games and visual novels.
- Use the ChatGPT or DeepSeek chat in the Reader tab for extra explanation.

**Dictionary**

- Import Yomichan, Migaku and DSL dictionaries.
- Look up words by tapping or dragging over the text.
- See pitch accent and frequency information.
- Use recursive search, dictionary history and wildcard search.

**Cards in AnkiDroid**

- Send a word or sentence to AnkiDroid with one action.
- Add a screenshot from the video and audio of the sentence to the card.
- Use Card Creator for full control, Instant Export for speed, and custom export profiles, enhancements and quick actions.
- Enhancements add extra fields and data, for example sentence audio or pitch information.

**Other**

- Modular settings, light, dark and winter themes.

## What this fork adds

- **Chinese (Mandarin) target language** with segmentation, dictionary lookup and Chinese-specific settings. See below.
- **Per-language data profiles:** each target language (`ja-JP`, `zh-CN`, `en-US`) has its own Isar database, dictionary resources, caches, dictionary history and media source settings. Switching the target language in the settings shows a confirmation and restarts the app. App-wide settings and AnkiDroid stay shared.
- **Anki reading fix for Chinese cards:** the `Furigana` field of new Chinese cards is filled with `<ruby>term<rt>reading</rt></ruby>`, so AnkiDroid shows pinyin on the card. Old cards with an empty `Furigana` field must be recreated or fixed in Anki.
- **TTS Sentence Audio:** a button in the Card Creator speaks the sentence field with Google Translate TTS and stores an MP3. Long text is split into parts of up to 180 characters and joined into one file. It is registered in the default Anki mappings for `ja-JP`, `zh-CN` and `en-US`. TTS needs a network connection and sends the sentence text to Google Translate.
- **DeepSeek provider in the Reader AI tab:** choose ChatGPT or DeepSeek in the AI settings dialog and store a separate API key for each. DeepSeek requests go to `api.deepseek.com`. Keys are provided by the user and are stored only in the local app settings.
- **Winter theme and branding:** the app is named Yukijisho, has a winter-themed icon and splash screen, and includes a dark-blue winter theme next to light and dark. Themes switch live without restarting the app.
- **Player fixes:** a network stream no longer closes when the app becomes inactive; notification artwork is only attached when a thumbnail file exists; a repeated Isar close no longer crashes the app.
- **Search fix:** Chinese wildcard search with `?` matches one character, not one UTF-8 byte.
- **Internal cleanup:** `AppModel` was split into `AppTheme`, `AppSettings` and `AppFiles`; tests cover the theme and Chinese language logic.

## Chinese language support

Select `中文` as the target language in the app settings.

- **Segmentation:** vendored `dart_jieba` segmenter with the `dict.big.txt` dictionary.
- **Dictionary search:** exact term lookup, exact pinyin lookup by the `reading` field, simplified and traditional character conversion, longest-prefix lookup, `startsWith` fallback and wildcard (`?`, `？`, `*`) search.
- **Sentence handling:** Chinese sentence boundaries, closing quotes and brackets.
- **Display settings:** script (`auto`, simplified, traditional), font (`auto`, Noto Sans SC, Noto Sans TC, system) and text size (12 to 32).
- **Bundled fonts:** Noto Sans SC and Noto Sans TC. The TTU Ebook Reader gets matching font rules for Chinese.
- **Sources:** Chinese Forvo pronunciations, YouTube `zh`, `zh-CN`, `zh-TW`, `zh-Hans` and `zh-Hant` subtitle tracks, and a default Chinese Anki mapping without Japanese-only enhancements.
- **Licenses:** Chinese dictionary, `dart_jieba`, OpenCC tables and Noto fonts have license notices in `yuuna/assets/licenses/`.

## Screenshots

<table>
  <tr>
    <td><img src="docs/screenshots/home-yukijisho-winter.png" alt="Yukijisho 2.9.1 home screen with winter theme"></td>
    <td><img src="docs/screenshots/home-yukijisho-beta.png" alt="Yukijisho Beta 2.10.0-beta.1 home screen"></td>
  </tr>
  <tr>
    <td align="center">Yukijisho 2.9.1 with the winter theme</td>
    <td align="center">Yukijisho Beta 2.10.0-beta.1</td>
  </tr>
</table>

These are real screenshots from a test phone. They show the home screen only.

## Installation

1. Download the latest APK from the [Releases](../../releases) page.
2. Allow installation from unknown sources for your file manager or browser if Android asks for it.
3. Install the APK. For Anki export, install AnkiDroid as well.

- **Package:** `app.jidoujisho.zh.beta` (Yukijisho Beta). It installs next to the original Jidoujisho (`app.arianneorpilla.yuuna`) and next to earlier `app.jidoujisho.zh` builds. Each package keeps its own data.
- **Android:** 7.0 (API 24) or newer. The release APK is built with the `android-arm64` Flutter target and tested on arm64 phones.
- **Signing:** local test builds and older beta APKs use the Android debug key (`forkDebug` in `yuuna/android/app/build.gradle`), so they update in place. CI and release APKs are signed with the private release key. A release-signed APK cannot be installed over a debug-signed beta; uninstall the old app first, which deletes its data.

## Updating

Install the new APK over the old one. Do not uninstall the app first.

- Android accepts an update only when the package name and signing key are the same.
- The fork keeps the package name, Hive keys and Isar folders the same between updates, so settings, dictionaries and profiles stay in place.
- If Android shows "App not installed", the installed build was probably signed with a different key. Removing it deletes its data. Make a backup first if needed.
- The beta package is separate from the upstream app and from the `app.jidoujisho.zh` package. Updates of one package do not touch the data of the others.

## Building from source

Requirements:

- Flutter `3.13.5` (Dart `3.1.2`), as pinned in `yuuna/.fvmrc` and `yuuna/.metadata`.
- JDK 11 or 17 and the Android SDK.
- Network access for Flutter and Gradle dependencies.

```bash
cd yuuna
flutter pub get
flutter build apk --target-platform android-arm64 --no-pub
```

The APK is written to `yuuna/build/app/outputs/flutter-apk/`.

Useful checks:

```bash
cd yuuna
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
```

Notes:

- The default release build uses the signing config `forkDebug`, which reads `~/.android/debug.keystore` (password `android`, alias `androiddebugkey`), so beta updates install in place. For a public release, create `yuuna/android/key.properties` (gitignored) with `storeFile`, `storePassword`, `keyAlias` and `keyPassword` pointing to a private keystore kept outside the repository, then build with the release key:

  ```bash
  flutter build apk --target-platform android-arm64 --no-pub --android-project-arg=releaseSigning=true
  ```

  The APK is signed with v1, v2 and v3 signatures using that key. Back up the keystore and passwords: future updates must be signed with the same key. A release-key APK cannot be installed over a debug-signed beta build.
- In GitHub Actions, the repository secrets `ANDROID_KEYSTORE_BASE64` (base64 of the keystore), `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD` enable the same release signing; without them (forks, pull requests) CI falls back to the debug key. Pushing a `v*` tag builds the arm64 APK and attaches it to the GitHub release for that tag, creating the release if needed.
- On Windows without Developer Mode, Flutter cannot create `.symlinks/plugins`. Create the links or enable Developer Mode before Flutter commands.
- Upstream's generated files are committed. Run `flutter pub run build_runner build --delete-conflicting-outputs` only if you change models or i18n sources.
- GitHub Actions runs analyze, tests and the arm64 build on every change to `yuuna/**`; see `.github/workflows/main.yml`.

## Compatibility

- **Android only** in this fork. The `ios/` and `windows/` folders come from upstream; this fork does not build or test them.
- Tested on a physical Android 16 phone (Xiaomi, HyperOS, arm64) and on Android 11 and Android 16 emulators.
- **16 KB page-size devices are not supported yet.** APKs install with a warning, but the arm64 build crashes at launch because native libraries use 4 KB alignment. This needs a newer Flutter engine and native libraries built with 16 KB alignment.
- AnkiDroid is needed for card export and for the Anki integration. Other features that call external services (YouTube, Forvo, ChatGPT, DeepSeek, Google TTS) need network access and depend on those services.

## Known limitations

- This is a **beta**. Some recent features were checked by static analysis and on a device only partly. Manual checks on the phone were not done for: language profile switching, the DeepSeek dialog and a live request, the TTS button, and creating a new Chinese card in AnkiDroid (the phone blocked simulated input).
- Existing Chinese Anki cards with an empty `Furigana` field do not show pinyin. Only cards created after the fix fill `Furigana` automatically.
- The app UI uses English labels. New settings captions are in English.
- Pinyin lookup matches the `reading` field exactly. There is no tone-insensitive or fuzzy pinyin search.
- Simplified and traditional conversion is character by character and does not convert regional phrases.
- `dict.big.txt` is loaded from text on first use. The first start with Chinese can take a moment.
- More details are in [docs/KNOWN_ISSUES.md](docs/KNOWN_ISSUES.md) and [CHANGELOG.md](CHANGELOG.md).

## Support and contact

Yukijisho is free software under GPL-3.0 and has no paid features. Donations are optional and help with development:

- **Donations:** <https://boosty.to/tougefighter/donate>
- **Telegram:** [@onetwothrr](https://t.me/onetwothrr) for questions, feedback and feature suggestions

## Credits and upstream

Original Jidoujisho, its design and most of the code were made by **Arianne Orpilla** ([arianneorpilla](https://github.com/arianneorpilla)) and the Jidoujisho contributors.

- Upstream repository: <https://github.com/arianneorpilla/jidoujisho>
- Base version: Jidoujisho `2.9.1`, commit `cc7e49256bb81a64f6bcabfa2bb9a75920bba293`
- Original logo and branding: suzy and Aaron Marbella. The fork icon and splash images are a modified winter variant.
- Upstream docs, FAQ and wiki: <https://github.com/arianneorpilla/jidoujisho/wiki>

Changes made by this fork are listed in [CHANGELOG.md](CHANGELOG.md). This fork does not claim to be the official Jidoujisho app.

<!-- readme: contributors -start -->
See the upstream project and this repository for contributor lists.
<!-- readme: contributors -end -->

Third-party components bundled with the app (full texts are in `yuuna/assets/licenses/`):

| Component | License |
| --- | --- |
| Jidoujisho / Yukijisho code | GPL-3.0 |
| `dart_jieba` | MIT |
| `dict.big.txt` (from jieba_flutter) | GPL-3.0 |
| OpenCC conversion tables | Apache-2.0 |
| Noto Sans SC / Noto Sans TC fonts | SIL OFL 1.1 |
| ッツ Ebook Reader | BSD-3-Clause |
| IPADIC | NAIST license |
| Ve | MIT |
| `youtube_explode_dart` (vendored) | BSD-3-Clause |

Other Flutter and Dart dependencies use their own licenses, which Flutter shows in the app's license page.

## License

Yukijisho is free software under the **GNU General Public License v3.0**. The full license text is in [LICENSE](LICENSE).

This fork is a modified version of Jidoujisho and is distributed under the same license. If you distribute a build of this fork, the GPL-3.0 requires you to provide the corresponding source code and keep the license and copyright notices. The source for released builds is this repository. This text is a summary, not legal advice.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md). Report security problems as described in [SECURITY.md](SECURITY.md). Plans are in [ROADMAP.md](ROADMAP.md).

