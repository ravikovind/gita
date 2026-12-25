# श्रीमद् भगवद् गीता — Bhagavad Gita (Hindi & English)

An open-source, offline-first **Bhagavad Gita** app built with Flutter, featuring all 18 chapters, Sanskrit shlokas, Hindi & English translations/commentaries, and **Gita AI** — a local-first Retrieval-Augmented Generation (RAG) assistant powered by on-device language models.

- **Web App:** [bhagavad-gita-india.web.app](https://bhagavad-gita-india.web.app) · [shrimadbhagavadgita.web.app](https://shrimadbhagavadgita.web.app)
- **Repository:** [github.com/ravikovind/gita](https://github.com/ravikovind/gita)
- **License:** [MIT License](LICENSE)

---

## Features

- **Complete Scripture:** All 18 chapters and 700+ verses in Sanskrit, Hindi, and English with translations and commentaries.
- **Gita AI (Local-First RAG):**
  - Hybrid **BM25 + vector semantic search** (`gita/embeddings.bin`) grounded in Bhagavad Gita verses.
  - Optional **on-device LLM inference** on mobile & desktop via `flutter_edge_ai` (`llama.cpp` + `LiteRT-LM`) — runs offline with no cloud AI API keys.
  - Multi-session conversation history and cached responses persisted locally with encrypted `HydratedBloc`.
- **Voice Input & Read Aloud:** Native speech-to-text (`speech_to_text`) and text-to-speech (`flutter_tts` on mobile/macOS/Windows, Web Speech API on Web).
- **Customization & Sharing:** Adjustable reading font sizes, light/dark themes, bookmarks, search, and shareable verse text.
- **Web Wasm & SEO:** Compiled with Flutter WebAssembly (`--wasm`) and pre-rendered static SEO pages for all chapter and verse routes (`tool/prerender_seo.js`).
- **Privacy-First:** Free, no ads, no accounts, and no prompt/chat collection on external servers.

---

## Supported Platforms

| Platform | Status | CI/CD Workflow |
| --- | --- | --- |
| **Android** | Supported (APK & Play Store AAB) | `.github/workflows/android-release.yml`, `.github/workflows/android-playstore.yml` |
| **Web (Wasm)** | Live on Firebase Hosting | `.github/workflows/web-firebase.yml` |
| **Linux (x64)** | Supported (Native & Snap) | `.github/workflows/linux.yml` |
| **Windows (x64)** | Supported | `.github/workflows/windows.yml` |
| **iOS** | Unsigned CI build | `.github/workflows/ios.yml` |

---

## Local Development

### Prerequisites
- Flutter SDK (Dart `>=3.0.6 <4.0.0`)
- Node.js 20+ (for Web SEO pre-rendering & sitemap generation)
- **Linux desktop builds:** `clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev`, `liblzma-dev`, and `libstdc++-14-dev` (matching your GCC toolchain)

### Run & Build

```bash
# Install dependencies
flutter pub get

# Run locally
flutter run

# Run static analysis and tests
flutter analyze && flutter test
```

#### Platform Release Builds

```bash
# Web (Wasm) + SEO pre-rendering + Firebase Hosting deploy
flutter build web --wasm
node tool/prerender_seo.js
firebase deploy --only hosting

# Android
flutter build apk --release
flutter build appbundle --release

# Linux / Windows
flutter build linux --release
flutter build windows --release
```

---

## Project Structure

```text
lib/
├── core/        # Routing (go_router), theme, constants, storage helpers
├── data/        # Repositories & local JSON/data services
├── gita/        # Scripture BLoC state management
├── l10n/        # English & Hindi localizations
├── localization/# App locale BLoC
├── pages/       # Home, Chapter, Shloka, Ask Gita (AI), Settings, Legal/Info pages
├── rag/         # BM25/Vector/Hybrid retrievers, prompt builder, Edge AI & voice services
└── theme/       # Theme BLoC
tool/
└── prerender_seo.js  # Generates static SEO HTML pages under build/web/
```

---

## Contributing

Contributions, bug reports, translations, and feature PRs are welcome!

1. Fork the repository and create a feature branch.
2. Run `flutter analyze && flutter test` before opening a pull request.
3. Never commit files under `secrets/`, `*.jks`, `android/key.properties`, or service-account JSONs (ignored via `.gitignore`).

---

## Acknowledgments & Author

- **Scripture Data:** Sourced from [Pt. Prashant Tripathi](https://github.com/ptprashanttripathi)'s Bhagavad Gita API data.
- **Author:** **Ravi Kovind** ([hey.ravikovind@gmail.com](mailto:hey.ravikovind@gmail.com))
- **License:** Open-source under the [MIT License](LICENSE).
