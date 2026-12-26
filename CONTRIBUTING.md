# Contributing

Thank you for your interest in Yukijisho. This is an independent fork of Jidoujisho. It is not the official Jidoujisho project.

## Before you start

- For bugs or ideas in the original app that are not related to fork changes, you can also report them upstream: <https://github.com/arianneorpilla/jidoujisho/issues>.
- Do not report security problems in public issues. See [SECURITY.md](SECURITY.md).
- Check existing issues before opening a new one.

## Reporting bugs

Use the Bug Report issue template and include:

- app version and build number (shown on the home screen);
- Android version, device model and architecture;
- steps to reproduce;
- what you expected and what happened;
- relevant screenshots or logcat output, with personal data and API keys removed.

## Suggesting features

Use the Feature Request template. Describe the problem first, then the proposed solution. You can also send ideas to the maintainer on Telegram: [@onetwothrr](https://t.me/onetwothrr). Do not promise or request paid features; the project stays free under GPL-3.0.

## Development setup

Requirements: Flutter 3.13.5 (Dart 3.1.2), JDK 11 or 17, Android SDK.

```bash
cd yuuna
flutter pub get
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
flutter build apk --target-platform android-arm64 --no-pub
```

The project has existing info-level analyzer notices in upstream code and vendored `third_party/` code. New code should not add errors or warnings.

## Pull requests

1. Make a fork of this repository and a topic branch.
2. Keep changes focused. Do not mix refactoring with feature work.
3. Do not change `applicationId`, Hive keys, Isar folders or schemas unless the change is required and described. Updates must keep user data.
4. Keep the package installable over the previous build. Raise `versionCode` when you prepare a build for installation over an older one.
5. Run analyze and tests before you open a pull request.
6. Describe what you changed, why, and what you tested on a device. If you did not test something, say so.
7. Update `CHANGELOG.md` and `docs/KNOWN_ISSUES.md` when needed.

## License of contributions

By contributing, you agree that your contributions are licensed under GPL-3.0, the same license as the project. Keep copyright, license and attribution notices of upstream and third-party components. Do not add assets, code or models with a non-free or unknown license.

## Code of conduct

All contributors must follow [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
