# Engineering Practices Deep-Dive: What an Audit-and-Fix Pass Taught Us

Real lessons from auditing and fixing `ravikovind/gita`'s non-RAG architecture: bloc design, secrets, native build dependencies, and error handling. Same "what actually happened" style as [`rag_deep_dive.md`](rag_deep_dive.md).

---

## 1. God Object / Single Responsibility

**What we found:** `RagBloc` was 813 lines doing six separate jobs in one class — indexing, chat Q&A, session management, answer caching, LLM model lifecycle, and voice settings. Any change to one risked breaking an unrelated one, and none of it was unit-testable without spinning up the whole bloc.

**The fix:** Extracted the *pure logic* (no bloc state, no async, no side effects) into two plain classes:
- `RagQueryAnalyzer` — language detection, follow-up detection, person-lookup detection.
- `RagSessionStore` — session upsert, cache LRU eviction, history extraction, citation resolution.

`RagBloc` itself shrank by ~200 lines and now reads as "wire events to these helpers," not "do everything inline."

**The lesson:** A bloc/controller should be *glue*, not *logic*. If a method has no `emit()` call and doesn't touch bloc state, it doesn't need to live inside the bloc — move it to a static/pure class. Pure functions are trivially unit-testable (see `test/rag/rag_query_analyzer_test.dart`, `test/rag/rag_session_store_test.dart`) without constructing a bloc, a retriever, or mocking anything.

---

## 2. Security Theater vs. Real Secrecy

**What we found:** `lib/core/utils/contants.dart` had `const kPassword = 'Git@';` — used to derive the AES key that "encrypts" the local `HydratedBloc` storage (bookmarks, AI chat history). The repo is public MIT-licensed source. Anyone could read the key. The encryption protected against nothing — it was obfuscation wearing encryption's clothes.

**The fix:** Generate a random 256-bit secret once per device, store it in the OS keychain (`flutter_secure_storage` → Android Keystore / iOS & macOS Keychain / Windows Credential Locker). Never appears in source, differs per install.

**The catch that mattered more than the fix itself:** A naive "just change the key" ships a surprise data-wipe to every existing user — their old box was encrypted with the old key, and the new key can't decrypt it, so the app's existing corruption-recovery path would silently **delete their reading progress and chat history** on update. Fixed by checking whether `hydrated_box.hive` already exists on disk *before* deciding: if it does, this is an upgrade — keep using the legacy key so it keeps decrypting; only a truly fresh install gets the new random secret.

**The lesson:** A security fix that breaks existing users' data isn't a fix, it's an incident. Always ask "what happens to data already encrypted under the old scheme?" before rotating a key — migrate or stay compatible, never just swap.

---

## 3. A Flutter Plugin's Native Build Is NOT Runtime-Conditional

**What we found (the expensive way — by actually running the build):** Added `flutter_secure_storage` and wrote Dart code that only calls it on Android/iOS/macOS/Windows, explicitly skipping Linux. Assumed that made Linux safe. Ran `flutter build linux --debug` anyway to check:

```
CMake Error: libsecret-1>=0.18.4 not found
```

**Why the "we never call it on Linux" reasoning was wrong:** A plugin declared for a platform in its `pubspec.yaml` gets *compiled* for that platform's native toolchain the moment the platform's build runs — regardless of whether any Dart code path ever invokes it at runtime. `flutter build linux` compiles `flutter_secure_storage_linux`'s CMake target unconditionally because the plugin says it supports Linux; your Dart-level `if (!isLinux)` guard only affects what happens *after* the binary exists, not whether it compiles.

**The fix:** Added `libsecret-1-dev` to the CI install step (`release-linux.yml`), the README prerequisites, and `libsecret-1-0` to `snapcraft.yaml`'s `stage-packages` — because even a dynamically-linked symbol that's never called still needs to *resolve* at load time inside a strict-confinement snap's sandboxed library path.

**The lesson:** "My code doesn't call that on this platform" ≠ "this platform's build is unaffected." If you add a plugin with multi-platform support, test/verify every platform's *build*, not just the platforms you intend to exercise at runtime. When possible, actually run the build rather than reasoning about it — the CMake error said exactly what was needed, in under a minute, versus potentially discovering it days later in a failed CI release job.

---

## 4. Swallowed Errors Are a Debugging Tax You Pay Later

**What we found:** `Service.chapters()` caught any exception and rethrew a generic `Exception('Chapters not found!')`, discarding the real cause (bad JSON? missing asset? schema drift?). `GitaBloc`'s catch blocks did `catch (_) { emit(...) }` — errors vanished with zero trace, never reaching Crashlytics.

**The fix:** Preserve the original error and stack trace (`Error.throwWithStackTrace`), and report non-fatal errors to Crashlytics from the bloc layer so production failures are actually visible instead of manifesting only as "the chapter list is empty, for unknown reasons."

**The lesson:** A `catch` block that doesn't log, doesn't rethrow with context, and doesn't surface to observability is a black hole. The bug still happens in production — you just lose the ability to find out why.

---

## 5. Fail Loud at the Boundary, Not Silently Deep Inside

**What we found:** `Service._computeChapters` merged three JSON files (`chapters.json`, `shlokas.json`, `commentary.json`) by chapter number with no validation. If a chapter's entry ever went missing from `shlokas.json` (a bad edit, a bad merge), the code would silently produce a `Chapter` with an **empty verse list** — no crash, no warning, just a chapter that renders as blank in the app.

**The fix:** `Service.validateShape` checks structural invariants (every chapter has a matching shlokas entry, required keys are present and correctly typed) and throws a `FormatException` with a specific message the moment the three files are decoded — before any `Chapter` objects get built from bad assumptions.

**The lesson:** Validate external/generated data (JSON assets, API responses, config files) at the boundary where you parse it, not implicitly by hoping every downstream `?? []` fallback happens to degrade gracefully. A loud `FormatException` at build/test time beats a quiet empty-list bug a user reports weeks later.

---

## 6. Quick Reference: Questions Worth Asking Before You Ship

| Change | Question to ask | What it would have caught here |
| --- | --- | --- |
| Rotating any secret/key | What happens to data already encrypted under the old one? | Key swap would have wiped existing users' local data |
| Adding a native plugin | Does every *target platform's build* still succeed, not just the ones I call it on? | `flutter build linux` broke despite never calling the plugin on Linux |
| Writing a new safety regex | Does it match ordinary, in-domain phrasing — not just attack strings? | "act as" matched "Krishna act as a charioteer" |
| Splitting/lazy-loading a shared data file | Do *all* consumers of that file actually read only part of it? | RAG indexing needs the full corpus regardless of per-chapter sharding |
| Adding a `catch` block | Does it log/report the real error, or just the fact that *something* failed? | Silent `catch (_)` hid real asset-load failures from Crashlytics |
