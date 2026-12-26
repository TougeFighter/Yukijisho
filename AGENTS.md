# Agent guide for Yukijisho

Yukijisho is an independent GPL-3.0 fork of Jidoujisho for Android.
The active app is the Flutter project in `yuuna/` (Flutter 3.13.5, Dart 3.1).
`chisa/` and `legacy/` come from upstream and are not changed by this fork.

## Rules

- Answer the user in the language the user writes in.
- Keep changes small and focused. Match the existing code style.
- Do not change the app version, `versionCode`, package name or app label unless asked.
- Never commit secrets, API keys, passwords, tokens or local machine paths.
- Keep GPL-3.0 and upstream credits. Do not call the fork official Jidoujisho.
- Commit messages: short imperative English subject (up to 72 characters).
  Do not add AI footers or `Co-Authored-By` lines.
- Do not rewrite pushed history, force-push or delete branches without an explicit request.
- Do not push to GitHub unless the user asks.
- `WORKLOG.md` and `PROJECT_STATUS.md` are local, gitignored notes. Never commit them.
- `README.md` (English) and `README_RU.md` (Russian) must stay in sync.
- Icon source: `docs/assets/氷雪の妖精少女バッジ.png`.

## Toolchain (Windows PC, Git Bash)

- Flutter: `/c/tc/bin/flutter/bin/flutter --no-version-check`
- Environment for builds:
  `ANDROID_SDK_ROOT=C:/tc/android-sdk ANDROID_HOME=C:/tc/android-sdk JAVA_HOME=$(cygpath -m /c/tc/bin/jdk17) PUB_CACHE=C:/tc/pub-cache`
- Release build in `yuuna/`: `flutter build apk --target-platform android-arm64 --no-pub`.
  It takes about 12 minutes and writes `build/app/outputs/flutter-apk/app-release.apk` (about 510 MB).
  Run long jobs in the background and wait for the exit code. Do not assume success without the log.
- Checks in `yuuna/`: `flutter analyze --no-fatal-infos --no-fatal-warnings` and `flutter test`.
- Code generation in `yuuna/`: `flutter pub run build_runner build --delete-conflicting-outputs`.
- GitHub CLI: `/c/Program Files/GitHub CLI/gh.exe`.

## Layout

- `yuuna/lib/` app code; `yuuna/android/` Android resources (launcher icons in `res/mipmap-*`,
  adaptive foreground in `res/drawable-*`).
- `docs/` release notes, screenshots and icons. Release notes live in `docs/releases/`.
