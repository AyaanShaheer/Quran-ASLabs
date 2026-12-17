# Environment Inspection Report — Milestone 0

Inspected 2026-12-15 on this machine. Evidence-based: every row below was
checked by command, not assumed.

## Workspace

| Check | Result |
|---|---|
| Project dir `/mnt/d/Quran-AS` | **Empty** (0 entries) — greenfield, nothing to preserve |
| Git repo | No (not initialised; no commit/push made) |
| Free disk on `D:` | 658 GB available — sufficient for Flutter + Android SDK |

## Host / OS

| Check | Result |
|---|---|
| Environment | WSL2 (Linux kernel 5.15.167, x86_64) |
| Distro | Ubuntu 24.04.4 LTS |
| CPU / RAM | 4 threads / 5.8 GB RAM — usable for `analyze`/unit tests; tight for full Android release builds + emulator simultaneously |

## Toolchain (verified)

| Tool | WSL2 | Notes |
|---|---|---|
| Flutter | ❌ `command not found` | Not in PATH; not in `~/flutter`, `/opt/flutter`, snap, or shallow Windows locations |
| Dart | ❌ `command not found` | Ships with Flutter |
| Java/JDK | ❌ not found | Required for Android/Gradle builds |
| `adb` / `sdkmanager` (Linux) | ❌ not found | — |
| Xcode / CocoaPods | ❌ | Expected on Linux; iOS impossible here |
| Git 2.43, Python 3.12, Node 26 | ✅ | Available |
| Network DNS | ✅ resolves `storage.googleapis.com` | SDK download feasible |

Windows-side traces (via `/mnt/c`): Flutter tool state exists
(`AppData/Roaming/.flutter`, `.flutter_tool_state` — Flutter ran here at some
point) but **no Flutter SDK directory was found** in the searched locations.
An **Android SDK exists Windows-side**:
`C:\Users\<user>\AppData\Local\Android\Sdk` with platforms `android-33`,
`android-34`, build-tools `30.0.3`/`34.0.0`, platform-tools, emulator, and
system images. Android Studio itself was not found under `C:\Program Files\Android`.

## Conclusions & decisions

1. **Milestone 1 is blocked on SDK installation**, not on design. Recommended
   path: install current **stable Flutter on Windows** (where the Android SDK
   already lives) + a JDK 17 (the JDK bundled/compatible path chosen at install
   time), verify with `flutter doctor -v`, then `flutter create`. Alternative:
   full Linux install in WSL2 (Flutter + JDK 17 + Linux Android SDK ~several GB)
   — viable, but duplicates the existing Windows SDK and Gradle-on-`/mnt/d`
   (WSL drvfs) builds are slower and symlink-fragile.
2. **Android-first.** iOS target is prepared in-repo but builds only on macOS/Xcode.
3. **`flutter create` has NOT been run.** Hand-creating `lib/` without the SDK
   would be unverifiable and would fight the generator. Project structure is
   specified in `docs/ARCHITECTURE.md` and materialised in Milestone 1.
4. RAM (5.8 GB) ⇒ prefer physical-device testing; avoid emulator + release
   build concurrently; close browser/IDE background processes during builds.

## Exit criteria for unblocking Milestone 1

- [x] Flutter stable installed; `flutter --version` + `flutter doctor -v` recorded here
- [x] JDK present (Android Studio bundled JBR); Android toolchain accepted
- [x] Product-owner approval to proceed from Milestone 0 → 1

## Milestone 1 verification (2026-12-15, Windows-side install)

- **Flutter 3.50.3 stable** at `C:\src\flutter` (not on PATH — invoke by full
  path, see README), **Dart 3.14.3**, Android Studio at
  `C:\Program Files\Android\Android Studio` (bundled JDK for Gradle).
- `flutter doctor -v`: Flutter ✓, Android SDK 34 + platform android-36 ✓,
  Chrome ✓, network ✓. Remaining warnings irrelevant to this app:
  Visual Studio missing (Windows-desktop target only; project is android/ios)
  and flutter/dart not on PATH.
- Android SDK licences accepted during Milestone 1 (`sdkmanager --licenses`).
- **Gotcha — Gradle download timeout:** first `flutter build apk --debug`
  timed out downloading gradle-9.5.0 from services.gradle.org (Java prefers a
  blackholed IPv6 route here; curl works). Workaround used:
  `set JAVA_TOOL_OPTIONS=-Djava.net.preferIPv4Stack=true` before the build.
  Needed only until the distribution + dependencies are cached.
- **Gotcha — Kotlin incremental cache:** builds failed closing incremental
  caches under `build/.../compileDebugKotlin` on D:. Fixed with
  `kotlin.incremental=false` in `android/gradle.properties` (documented there).
- `flutter analyze` → **No issues found** · `flutter test` → **11/11 passed**
- `flutter build apk --debug` → **succeeded** (314 s, `app-debug.apk` 159 MB,
  debug-signed only — explicitly *not* a release artefact). The app was not
  run on a physical device or emulator in Milestone 1.
