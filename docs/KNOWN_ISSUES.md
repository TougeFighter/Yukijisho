# Known issues

This list describes the current beta fork (`2.10.0-beta.1`, build 209). It is not a full list of upstream Jidoujisho issues.

## Build and compatibility

- **16 KB page-size devices:** the arm64 APK crashes at launch because `libflutter.so` and other native libraries use 4 KB alignment. Fixing this needs a newer Flutter engine and native libraries built with 16 KB alignment.
- **Signing:** local builds use the `forkDebug` signing config with `~/.android/debug.keystore` unless `--android-project-arg=releaseSigning=true` is passed. CI builds are signed with the private release key from GitHub Actions secrets; local release signing reads `yuuna/android/key.properties` (gitignored). The keystore and passwords stay outside the repository and must be backed up. A release-key APK does not install over a debug-signed beta; uninstall it first, which deletes its data.
- **Platforms:** only Android is built and tested in this fork. The `ios/` and `windows/` folders are inherited from upstream.
- **Input tests:** on the test phone (Xiaomi, Android 16), MIUI blocks `adb shell input`, so several screens could not be checked by simulated input.

## Features not fully verified on a device

- Switching the target language and the new per-language profiles.
- DeepSeek settings dialog and a live request to `api.deepseek.com`.
- The `TTS Sentence Audio` button and a live Google Translate TTS request.
- Creating a new Chinese card from the app and checking that pinyin shows in AnkiDroid.
- Winter theme and theme switching were checked mainly by tests and logs.

## Chinese language

- **Old Anki cards:** cards created before build 209 have an empty `Furigana` field. The default Anki template shows reading only through `Furigana`, so these cards do not show pinyin. Recreate them or edit the template in Anki.
- **Pinyin search:** matches the `reading` field exactly. There is no tone-insensitive or fuzzy pinyin search.
- **Simplified/traditional conversion:** converts characters one by one and does not convert regional phrases such as `软件` / `軟體`.
- **First start:** `dict.big.txt` (about 9 MB) is parsed on first use. If loading fails, segmentation falls back to single characters.
- **UI language:** new labels are in English, like the rest of the app UI.
- **Font size:** `chinese_text_size` is applied to the dictionary and the TTU reader initial size; other text surfaces keep their own settings.
- **Mokuro:** the text layer was not changed. Its Chinese font display was not checked on a device.

## AI and TTS

- **API keys:** ChatGPT and DeepSeek keys are stored in local app settings. No keys are bundled with the app. The TTS and AI requests depend on external services that may change.
- **TTS privacy:** sentence text is sent to Google Translate TTS. TTS needs a network connection.
- **DeepSeek verification:** request handling exists in code, but a live request was not tested on a device.

## Upstream limitations (unchanged)

- Image-based subtitles such as PGS are not supported.
- Yomichan dictionaries with `structured-content` are not supported.
- Automatic YouTube captions may be wrong.
- Update frequency and upstream maintenance are outside this fork's control.
