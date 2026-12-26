<p align="center">
  <img src="branding/output/02-github-social-preview.svg" alt="Bhagavad Gita: Hindi, EN & AI" width="100%" />
</p>

<h1 align="center">श्रीमद् भगवद् गीता — Bhagavad Gita: Hindi, EN &amp; AI</h1>

<p align="center">
  An open-source, offline-first <strong>Bhagavad Gita</strong> app built with Flutter — featuring all 18 chapters, Sanskrit shlokas, Hindi &amp; English translations/commentaries, and <strong>Gita AI</strong> (local-first RAG + on-device LLMs).
</p>

<p align="center">
  <a href="https://play.google.com/store/apps/details?id=com.gita">Google Play</a> ·
  <a href="https://snapcraft.io/gita">Snap Store</a> ·
  <a href="https://shrimadbhagavadgita.web.app">Web App</a> ·
  <a href="https://github.com/ravikovind/gita/releases">GitHub Releases</a> ·
  <a href="https://shrimadbhagavadgita.web.app/privacy-policy.html">Privacy Policy</a> ·
  <a href="LICENSE">MIT License</a>
</p>

---

## Features

- **Complete Scripture:** All 18 chapters and 700+ verses in Sanskrit, Hindi, and English with translations and commentaries.
- **Gita AI (Local-First RAG):**
  - Hybrid **BM25 + vector semantic search** (`gita/embeddings.bin`) grounded in Bhagavad Gita verses.
  - Optional **on-device LLM inference** on mobile & desktop via `flutter_edge_ai` (`llama.cpp` + `LiteRT-LM`) — runs offline with no cloud AI API keys.
  - Ask in English, Hindi, or Hinglish with multi-session chat history and cached responses stored locally with encrypted `HydratedBloc`.
- **Voice Input & Read Aloud:** Native speech-to-text (`speech_to_text`) and text-to-speech (`flutter_tts` on Android/iOS/macOS/Windows, Web Speech API on Web). *(Voice I/O is disabled on Linux desktop builds.)*
- **Customization & Sharing:** Adjustable reading font sizes, light/dark themes, bookmarks, search, and shareable verse/AI cards.
- **WebAssembly & SEO:** Compiled with Flutter Wasm (`--wasm`) and 720 pre-rendered static SEO route pages (`snap/
├── gui/                     # Snap Store desktop entry & icon
└── snapcraft.yaml           # core24 strict Snap recipe (dump plugin)
tool/prerender_seo.js`) deployed to Firebase Hosting.
- **Privacy-First:** Free, no ads, no accounts, and no Advertising ID collection in current builds. Crash diagnostics use Firebase Crashlytics (anonymous, auto-deleted within 90 days).

---

## Screenshots

<p align="center">
  <img src="branding/output/03-play-ss-01-read.png" alt="18 Chapters" width="24%" />
  <img src="branding/output/04-play-ss-02-gita-ai.png" alt="Ask Gita AI" width="24%" />
  <img src="branding/output/05-play-ss-03-voice.png" alt="Read, Listen & Share" width="24%" />
  <img src="branding/output/06-play-ss-04-privacy.png" alt="Free, Private & Open Source" width="24%" />
</p>

<p align="center">
  <img src="branding/output/12-desktop-ss-01-read.png" alt="Desktop Chapters View" width="32%" />
  <img src="branding/output/13-desktop-ss-02-gita-ai.png" alt="Desktop Gita AI View" width="32%" />
  <img src="branding/output/14-desktop-ss-03-shloka.png" alt="Desktop Shloka View" width="32%" />
</p>

<p align="center">
  <em>Generated using <a href="https://github.com/ravikovind/snap-x">ravikovind/snap-x</a> · see <a href="branding/README.md"><code>branding/README.md</code></a></em>
</p>

---

## Supported Platforms & CI/CD

Powered by a single unified 4-job workflow ([`.github/workflows/release.yml`](.github/workflows/release.yml)) sharing [`.github/actions/setup-flutter/action.yml`](.github/actions/setup-flutter/action.yml) (see [CI/CD HLD](.github/CICD_HLD.md)):

| Platform | Distribution / Status | CI/CD Job |
| --- | --- | --- |
| **Android** | [Google Play (`com.gita`)](https://play.google.com/store/apps/details?id=com.gita) & [GitHub Release APK](https://github.com/ravikovind/gita/releases/latest) | `linux-android` (`ubuntu-24.04`) |
| **Linux (x64)** | [Snap Store (`gita`)](https://snapcraft.io/gita) & [Direct tarball](https://github.com/ravikovind/gita/releases/latest/download/gita-linux-x64.tar.gz) | `linux-android` (`ubuntu-24.04`) |
| **Web (Wasm)** | Live on [shrimadbhagavadgita.web.app](https://shrimadbhagavadgita.web.app) & [bhagavad-gita-india.web.app](https://bhagavad-gita-india.web.app) | `web` (`ubuntu-latest`) |
| **Windows (x64)** | [Direct zip (`gita-windows-x64.zip`)](https://github.com/ravikovind/gita/releases/latest/download/gita-windows-x64.zip) | `windows` (`windows-latest`) |
| **macOS (14.0+)** | [Direct zip (`gita-macos.zip`, unsigned)](https://github.com/ravikovind/gita/releases/latest/download/gita-macos.zip) | `ios-macos` (`macos-latest`) |
| **iOS** | Unsigned CI artifact (`gita-ios-unsigned.ipa`) | `ios-macos` (`macos-latest`) |

### Install on Linux (Snap)

```bash
sudo snap install gita
```

> **macOS note:** Because `gita-macos.zip` is currently unsigned, macOS users need **Right-click → Open** (or `xattr -cr Gita.app`) on first launch.

---

## Local Development

### Prerequisites
- Flutter SDK (Dart `>=3.0.6 <4.0.0`)
- Node.js 20+ (Web SEO pre-rendering, Play Store scripts, `snap-x` branding)
- **Linux desktop builds:** `clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev`, `liblzma-dev`, and `libstdc++-14-dev` (matching your GCC toolchain)

### Run & Build

```bash
# Install dependencies
flutter pub get

# Run locally
flutter run

# Static analysis and tests
flutter analyze && flutter test
```

#### Platform Release Builds

```bash
# Web (Wasm) + SEO pre-rendering + Firebase Hosting deploy
flutter build web --wasm
node snap/
├── gui/                     # Snap Store desktop entry & icon
└── snapcraft.yaml           # core24 strict Snap recipe (dump plugin)
tool/prerender_seo.js
firebase deploy --only hosting

# Android
flutter build apk --release
flutter build appbundle --release

# Linux desktop + Snap (core24)
flutter build linux --release
snapcraft pack
flutter build windows --release
flutter build macos --release
```

#### Re-render Branding Graphics (`snap-x`)

```bash
snap-x check  branding/designs/*.mjs
snap-x render branding/designs/*.mjs --out branding/output
snap-x render branding/designs/02-github-social-preview.mjs --format svg --out branding/output
```

---

## Project Structure

```text
.github/
├── actions/setup-flutter/   # Shared Flutter SDK + pub cache composite action
├── workflows/release.yml    # Unified 4-job CI/CD (web, windows, ios-macos, linux-android)
└── CICD_HLD.md              # Architecture, timeouts, and OOM safeguards
branding/
├── designs/                 # Editable snap-x .mjs design sources
└── output/                  # Rendered store, social, and README SVG/PNG assets
distribution/
└── whatsnew/                # Google Play release notes (en-IN, en-US, hi-IN)
gita/                        # Chapters, shlokas, commentary JSON & RAG embeddings.bin
lib/
├── core/                    # Routing (go_router), theme, constants, storage helpers
├── data/                    # Repositories & local scripture data services
├── gita/                    # Scripture BLoC state management
├── l10n/                    # English & Hindi localizations
├── localization/            # App locale BLoC
├── pages/                   # Home, Chapter, Shloka, Ask Gita (AI), Settings, Legal/Info
├── rag/                     # BM25/Vector/Hybrid retrievers, Edge AI & voice services
└── theme/                   # Theme BLoC
snap/
├── gui/                     # Snap Store desktop entry & icon
└── snapcraft.yaml           # core24 strict Snap recipe (dump plugin)
tool/
├── prerender_seo.js         # Generates 720 static SEO HTML pages under build/web/
├── upload_playstore.js      # Zero-dep Google Play AAB uploader (env/.env backed)
└── upload_playstore_images.js # Uploads verified no-alpha Play Store graphics
web/
└── privacy-policy.html      # Static HTML Privacy Policy (Play Store crawler friendly)
```

---

## Environment & Security

- Copy `.env.example` to `.env` for local Play Store tooling (never commit `.env`).
- Environment variable names match GitHub Actions secrets: `FIREBASE_SERVICE_ACCOUNT`, `SNAPCRAFT_STORE_CREDENTIALS`, `PLAY_STORE_SERVICE_ACCOUNT_JSON`, `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, and `ANDROID_KEY_ALIAS`.
- `secrets/`, `.env*`, `android/keys/`, `android/key.properties`, `*.jks`, and `*.keystore` are excluded via `.gitignore`.

---

## Contributing

Contributions, bug reports, translations, and feature PRs are welcome!

1. Fork the repository and create a feature branch.
2. Run `flutter analyze && flutter test` before opening a pull request.
3. Ensure no secrets, keystores, or `.env` files are staged before committing.

---

## Acknowledgments & Author

- **Scripture Data:** Sourced from [Pt. Prashant Tripathi](https://github.com/ptprashanttripathi)'s Bhagavad Gita API data.
- **Publisher / Developer:** **JoiAmore** · Lead Developer: **Ravi Kovind** ([hey.ravikovind@gmail.com](mailto:hey.ravikovind@gmail.com))
- **License:** Open-source under the [MIT License](LICENSE).
