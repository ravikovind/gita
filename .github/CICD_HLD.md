# CI/CD High-Level Design (HLD)

Single-workflow, 4-job multi-platform CI/CD architecture for **Bhagavad Gita (`ravikovind/gita`)** across **Web**, **Windows**, **iOS**, **macOS**, **Linux**, and **Android**.

---

## Architecture Overview

```mermaid
flowchart TD
    E["Push to main / v* tag / workflow_dispatch"] --> CV["check-version (ubuntu-latest, 5m)"]

    CV -->|main or manual| J1["Job 1: web (ubuntu-latest, 20m)"]
    CV -->|version changed / tag / manual| J2["Job 2: windows (windows-latest, 35m)"]
    CV -->|version changed / tag / manual| J3["Job 3: ios-macos (macos-latest, 45m)"]
    CV -->|version changed / tag / manual| J4["Job 4: linux-android (ubuntu-latest, 45m)"]

    J1 --> FB["Firebase Hosting (2 sites + 720 SEO pages)"]
    J2 --> GH["GitHub Release v(version)"]
    J3 -->|macOS .zip| GH
    J3 -->|iOS unsigned .ipa| ART["Workflow Artifact"]
    J4 -->|Linux + APK| GH
    J4 -->|Signed AAB| GP["Google Play Store (internal/alpha/beta/prod)"]
```

---

## Jobs, Timeouts & Outputs

All jobs share [`actions/setup-flutter/action.yml`](./actions/setup-flutter/action.yml) (`subosito/flutter-action@v2` with `cache: true` + `flutter pub get`).

| Job | Runner | Timeout | Condition | Outputs & Targets |
| --- | --- | --- | --- | --- |
| **`check-version`** | `ubuntu-latest` | `5m` | Always | Extracts `version` from `pubspec.yaml`, sets `should_release` |
| **`web`** | `ubuntu-latest` | `20m` | `main` push or manual | Wasm web + 720 SEO pages → **Firebase Hosting** |
| **`windows`** | `windows-latest` | `35m` | `should_release == 'true'` | `gita-windows-x64.zip` → **GitHub Release** |
| **`ios-macos`** | `macos-latest` | `45m` | `should_release == 'true'` | `gita-ios-unsigned.ipa` (Artifact) + `gita-macos.zip` → **GitHub Release** |
| **`linux-android`** | `ubuntu-latest` | `45m` | `should_release == 'true'` | `gita-linux-x64.tar.gz` + `Gita-<ver>.apk` → **GitHub Release**; signed `.aab` → **Google Play** |

---

## Timeout & Out-of-Memory (OOM) Safeguards

1. **Explicit Job Timeouts:** Every job sets `timeout-minutes` (`5` / `20` / `35` / `45`) instead of GitHub's 360-minute default.
2. **Disk Space (`linux-android`):** Runs `jlumbroso/free-disk-space@main` first (~25+ GB reclaimed) and deletes `build/linux` right after archiving `gita-linux-x64.tar.gz` before Android Gradle starts.
3. **Disk Space (`ios-macos`):** Deletes `build/ios` and `Payload` right after zipping `gita-ios-unsigned.ipa` before starting `flutter build macos --release`.
4. **Gradle & Kotlin RAM Limits (`linux-android`):**
   - `android/gradle.properties`: `org.gradle.jvmargs=-Xmx2560m -XX:MaxMetaspaceSize=512m` and `org.gradle.workers.max=2`.
   - `GRADLE_OPTS`: `-Dorg.gradle.daemon=false -Dkotlin.daemon.jvm.options=-Xmx1024m` so persistent Gradle/Kotlin daemons don't exhaust runner RAM.
   - `android/app/build.gradle.kts`: pinned `ndkVersion = "28.2.13676358"` to avoid downloading two NDKs.

---

## GitHub Secrets Required

- **Web / Firebase:** `FIREBASE_SERVICE_ACCOUNT`
- **Android / Play Store:** `PLAY_STORE_SERVICE_ACCOUNT_JSON`, `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, `ANDROID_KEY_ALIAS`
- **GitHub Releases:** Automatic `GITHUB_TOKEN` (`contents: write`)
