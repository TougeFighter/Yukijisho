# Security Policy

## Supported versions

Only the latest build of the fork receives fixes. Current tree: `2.10.0-beta.1` (build 209).

## Reporting a vulnerability

Do not open a public issue for a security problem.

Use the private vulnerability reporting form on GitHub: open the repository's **Security** tab and choose **Report a vulnerability**. If that form is not available, open an issue asking the maintainer for a private channel, without details about the problem.

Please include:

- a description of the problem and its impact;
- steps to reproduce or a proof of concept;
- affected version and Android version;
- any suggested fix.

Do not include real API keys, passwords, or personal data in reports or screenshots.

## API keys and secrets

- Yukijisho does not ship ChatGPT, DeepSeek, or other API keys.
- User keys are stored in local app settings (Hive) on the device and are sent only to the provider the user selected.
- Do not commit keys, keystores, passwords, or personal data to the repository.

## Scope

This policy covers the Yukijisho fork code and repository. Problems in upstream Jidoujisho or third-party libraries should also be reported to their maintainers. Known non-security limitations are listed in [docs/KNOWN_ISSUES.md](docs/KNOWN_ISSUES.md).
