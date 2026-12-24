# PROJECT_STATUS — Chinese fork of Jidoujisho

## Base

- Repository: `https://github.com/arianneorpilla/jidoujisho`
- Base commit: `cc7e49256bb81a64f6bcabfa2bb9a75920bba293` (`Version bump`, version `2.9.1+200`)
- Active app: `yuuna/` (`chisa/` and `legacy/` are not changed)
- License: GPL-3.0

## Implemented

- [x] Added `ChineseLanguage` (`中文`, `zh-CN`, `zho`) and registered it in `AppModel.populateLanguages()`.
- [x] Vendored `dart_jieba` 1.0.1 in `yuuna/third_party/dart_jieba/` with SDK constraint lowered to Dart 3.0
      and extended CJK ranges. It compiles with the project's Dart 3.1.2.
- [x] Added `dict.big.txt` from `jieba_flutter` 0.2.0 as `yuuna/assets/language/chinese/jieba/dict.big.txt`.
      It is copied to application support on first use and loaded by the vendored segmenter.
- [x] `ChineseLanguage.textToWords` keeps the source text lossless (spaces, punctuation, Latin/digits),
      uses jieba for Han runs, and falls back to single characters if the segmenter is unavailable.
- [x] `ChineseLanguage.getGuessHighlightLength` limits segmentation to a 64-code-unit window.
- [x] `ChineseLanguage.getSentences` handles Chinese sentence boundaries and keeps closing quotes/brackets.
- [x] Added `prepareSearchResultsChineseLanguage` using the existing Isar database and schemas:
      exact term lookup, pinyin exact `reading` lookup, simplified/traditional character conversion
      (OpenCC table), longest-prefix lookup, `startsWith` fallback, wildcard support, history storage.
- [x] Added Chinese settings to `LanguageDialogPage` when `中文` is selected:
      script (`auto`, `simplified`, `traditional`), font (`auto`, Noto Sans SC, Noto Sans TC, system),
      and text size (12–32, default 18). Stored in Hive keys `chinese_script`,
      `chinese_font_family`, `chinese_text_size`.
- [x] Bundled Noto Sans SC and Noto Sans TC variable fonts once under
      `yuuna/assets/ttu-ebook-reader/fonts/` and declared them in `pubspec.yaml`.
- [x] `AppModel.textStyle` uses the selected Chinese font; `dictionaryFontSize` follows
      `chinese_text_size` when Chinese is active.
- [x] Subtitle styling uses the bundled fonts when selected or when the font field is empty for Chinese;
      `SubtitleOptionsDialogPage` accepts local Chinese font names and links to Chinese Google Fonts.
- [x] TTU Ebook Reader: new port `52061` for Chinese, injected `@font-face` rules, localStorage font and
      size keys, CSS variables, and resize event after `document.fonts.ready`.
- [x] YouTube subtitle track selection accepts `zh`, `zh-CN`, `zh-TW`, `zh-Hans`, `zh-Hant`.
      Trending button is hidden when no trending playlist exists for the language.
- [x] Forvo enhancement uses the Chinese pronunciation list class.
- [x] Added `zh-CN` default Anki mapping (enhancements and actions) without Japanese-only enhancements;
      added Chinese font fallbacks to the standard Anki model CSS in `MainActivity.java`.
- [x] Changed `applicationId` to `app.jidoujisho.zh`, app label to `Jidoujisho 中文`, and APK name prefix to
      `jidoujisho_zh` so the fork installs next to the original app.
- [x] Added license/attribution assets: Noto Sans SC/TC (OFL), `dart_jieba` (MIT), `dict.big.txt` (GPL-3.0),
      OpenCC conversion tables (Apache-2.0); registered them in `AppModel.injectAssetLicenses()`.
- [x] Added 9 English UI strings for Chinese settings to `strings.i18n.json` and `strings.g.dart`.

## Verification

- [x] `flutter pub get` succeeded on the PC toolchain (Flutter 3.13.5, Dart 3.1.2, JDK 11).
- [x] `flutter analyze` reports no errors and no warnings in project code.
      The remaining 35 info-level notices are style/documentation notices from the vendored
      `third_party/dart_jieba` and a few lint infos in new code.
- [x] Release APK build succeeded (first Gradle run downloaded dependencies, ~28 min total).
      - Universal APK: `yuuna/build/app/outputs/flutter-apk/app-release.apk` (480.8 MB, includes all ABIs).
      - arm64 split APK: `yuuna/build/app/outputs/apk/release/jidoujisho_zh_2.9.1-arm64.apk`
        (210.9 MB; copy at `yuuna/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`).
      - Both use the debug signing key from the upstream Gradle config; verify with `apksigner`.
- [x] Verified the built APK with `aapt2 dump badging`: package `app.jidoujisho.zh`, label `Jidoujisho 中文`,
      version `2.9.1` (arm64 versionCode `20002`), native code `arm64-v8a` only in the split APK.
- [x] Verified jieba segmentation and OpenCC conversion in a standalone Dart script:
      `我喜欢学习中文` → `我|喜欢|学习|中文`, `我喜歡學習中文` → `我|喜歡|學習|中文`,
      `图书馆`/`圖書館` stay whole, dictionary load `1523 ms`.
- [x] Added widget/unit tests in `yuuna/test/` (run with `flutter test` from `yuuna/`):
      - `chinese_language_test.dart` (15 tests): simplified and traditional segmentation,
        lossless mixed text, single-character fallback, highlight length, sentence splitting with
        quotes/punctuation/newlines, sentence range selection, OpenCC conversion.
      - `chinese_search_test.dart` (13 tests): real Isar database in a temp directory and the
        production search function in a separate isolate. Covers exact term, pinyin reading,
        simplified/traditional lookup, prefix fallback, startsWith, `?`/`？`/`*` wildcards,
        whitespace normalisation, result limits and search history.
      - Test run: `28 passed` with Flutter 3.13.5.
- [x] Review fix: Chinese wildcard search with `?` used Isar `termMatches`, where `?` matches one
      UTF-8 byte, not one Chinese character. Searches like `学?` returned nothing. Search now uses
      `*` in the Isar prefilter and applies a Unicode-aware wildcard regex in Dart.
- [x] Install fix: `applicationId` is `app.jidoujisho.zh` (upstream is `app.arianneorpilla.yuuna`),
      so the fork installs next to Jidoujisho and does not replace it. The earlier arm64 APK was
      the only usable file; the earlier `app-release.apk` had Flutter libs only for arm64, so
      32-bit phones could not install it. The fork now builds split APKs for all three ABIs:
      - `jidoujisho_zh_2.9.1-arm64.apk` (arm64-v8a, versionCode 20002)
      - `jidoujisho_zh_2.9.1-armeabi.apk` (armeabi-v7a, versionCode 20001)
      - `jidoujisho_zh_2.9.1-x86_64.apk` (x86_64, versionCode 20003)
      The release signing config `forkDebug` uses the same debug certificate as before
      (SHA-256 `db9ab294...`) and writes v1 JAR, v2 and v3 signatures.
      `apksigner verify --min-sdk-version 21` shows v1/v2/v3 true for all split APKs.
- [x] Emulator check (Android 11 / API 30, x86_64, WHPX, headless):
      - `jidoujisho_zh_2.9.1-x86_64.apk`, `-arm64.apk` and `-armeabi.apk` all install with
        `Success` on a clean system.
      - The app launches as `Jidoujisho 中文` (package `app.jidoujisho.zh`, separate from upstream
        `app.arianneorpilla.yuuna`) and shows the First-Time Setup screen. No crash in logcat.
      - `adb install -r -d` behavior: armeabi (20001) → arm64 (20002) is an upgrade and succeeds;
        arm64 → armeabi fails with `INSTALL_FAILED_VERSION_DOWNGRADE` unless the app is uninstalled
        first.
- [x] Emulator check on Android 16 (API 36), 4 KB page size: x86_64 and arm64 APKs install;
      x86_64 APK launches and shows the home screen.
- [ ] 16 KB page-size devices are NOT supported yet. On the Android 16 16 KB emulator the APKs
      install (with the system page-size compatibility warning), but the arm64 APK crashes at
      launch: `dlopen failed: ".../lib/arm64/libflutter.so" program alignment (4096) cannot be
      smaller than system page size (16384)`. `libflutter.so`, `libvlc.so`, `libisar.so` and other
      native libs are built with 4 KB alignment (NDK 21 / Flutter 3.13). Fixing this needs a newer
      Flutter engine and native libraries rebuilt with 16 KB alignment (NDK r28+), which is a large
      upgrade. HyperOS on Android 16 may also refuse to install such an APK.
- [ ] Not tested on a physical phone (Redmi Note 17 Pro, Android 16); AnkiDroid, WebView fonts
      and real dictionary search still need a manual check.

## Known limitations / next steps

- Dictionary search converts simplified/traditional characters 1:1 and does not convert regional phrases
  such as `软件` ↔ `軟體`.
- Pinyin lookup is exact `reading` matching; there is no tone-insensitive or fuzzy pinyin search.
- The UI shows English labels; new Chinese settings have English captions.
- `dict.big.txt` is loaded from text on first use (about 9 MB). Startup may take a moment while it is parsed.
- If the segmenter asset fails to load, Chinese text is split into single characters.
- `chinese_text_size` is applied to the dictionary font size and TTU initial font size; other text surfaces
  still use their existing font size settings.
- Mokuro text layer was not modified; check its font display on a device.

## Restart instructions

```bash
cd yuuna
flutter pub get
flutter analyze
flutter build apk --target-platform=android-arm64
```

On Windows without Developer Mode, Flutter cannot create `.symlinks/plugins` symlinks. Create directory
junctions there (for example with `mklink /J`) before running Flutter commands.

Build output (all ABIs): `flutter build apk --split-per-abi --no-pub`
- `yuuna/build/app/outputs/apk/release/jidoujisho_zh_2.9.1-arm64.apk`
- `yuuna/build/app/outputs/apk/release/jidoujisho_zh_2.9.1-armeabi.apk`
- `yuuna/build/app/outputs/apk/release/jidoujisho_zh_2.9.1-x86_64.apk`

Flutter also copies them to `yuuna/build/app/outputs/flutter-apk/app-<abi>-release.apk`.

## Install troubleshooting

- The fork package is `app.jidoujisho.zh`; upstream Jidoujisho is `app.arianneorpilla.yuuna`.
  Both apps can be installed at the same time.
- If the phone has an old test build of `app.jidoujisho.zh` signed with another key, Android shows
  "App not installed". Uninstall that old test build first, then install the new APK.
- For a 32-bit phone use `jidoujisho_zh_2.9.1-armeabi.apk`; for a 64-bit phone use
  `jidoujisho_zh_2.9.1-arm64.apk`. The old arm64-only APK cannot install on a 32-bit phone.
- APKs are signed with the local Android debug key. This is fine for personal testing;
  for public distribution, replace it with a private release key.
