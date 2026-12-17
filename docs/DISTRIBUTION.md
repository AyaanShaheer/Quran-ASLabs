# Distribution

**Status (Milestone 7, 2026-12-17):** pipeline implemented and verified
end-to-end (release APK + AAB build successfully; signing wired to
owner-held `key.properties` with a clearly-labelled debug fallback for QA
builds). **No publicly signed artefact exists yet** — that step needs the
product owner's keystore (see `RELEASE_SIGNING.md`). Current session
artefacts are signed `CN=Android Debug` and are QA-only.

## Android

### Build

```bat
set JAVA_TOOL_OPTIONS=-Djava.net.preferIPv4Stack=true
flutter build apk --release        :: website distribution
flutter build appbundle --release  :: Google Play
```

(The `JAVA_TOOL_OPTIONS` prefix works around this network's IPv6 route
blackholing Gradle downloads; harmless elsewhere. See
`ENVIRONMENT_REPORT.md`.)

Version source of truth: `version:` in `pubspec.yaml` (mirror in
`AppConfig.appVersion`). Checksums:
`certutil -hashfile app-release.apk SHA256` (Windows) /
`shasum -a 256 app-release.apk` (macOS/Linux).

### Website APK (initial public channel, owner-operated)

1. Configure release signing (`RELEASE_SIGNING.md`), bump version.
2. Build `app-release.apk`; record SHA-256 in `docs/releases/<version>.md`.
3. Publish APK + checksum + release notes on the official project website
   (**URL to be filled by the owner — intentionally not invented here**).
4. User install instructions to publish verbatim:

   > 1. Download `app-release.apk` from the official site above and check
   >    its SHA-256 against the published checksum.
   > 2. On Android, allow installation from your browser/files app when
   >    prompted ("Install unknown apps" for that source only).
   > 3. Open the downloaded file and tap **Install**.
   > 4. Updates: download the new APK the same way and install over the
   >    old one (data is kept). There is no in-app updater.

5. Never publish a debug-signed APK. Verify with `apksigner verify
   --print-certs` before uploading (see runbook).

### Google Play (optional, later)

Upload `app-release.aab`, enroll in Play App Signing at first upload,
complete store listing (including the data-safety form reflecting the
privacy posture: no data collected; audio streams to cdn.islamic.network
only on user action), staged rollout.

## iOS (macOS required)

- Target is prepared in-repo (`ios/` from `flutter create`); display name
  is `Quran & Sunnah Companion`. Version/build come from `pubspec.yaml`.
- Signing, certificates and provisioning are managed in Xcode with the
  owner's Apple Developer account — **never committed**.
- Build only on macOS with Xcode: `flutter build ios --release`, then
  Archive → TestFlight → App Store. Android APKs cannot install on iPhone.
- No background-audio capability is declared yet (foreground playback
  only); enabling it is a post-QA decision requiring device verification.

## Privacy policy

In-app summary: More → Privacy (no account, no ads/tracking, data stays
on-device; audio CDN contacted only on play/download). A public web page
must be published by the owner before store submission; its URL is not
invented in this repo.

## Release checklist (per release)

- [x] `flutter analyze` clean; full test suite green (61/61 at M7)
- [x] Content manifests verified; in-app Sources screen matches datasets
      (Tanzil CC-BY notice + ODbL hadith notice + translator/reciter credits)
- [x] Release pipeline builds APK + AAB; checksum process demonstrated
- [ ] **Owner:** release keystore configured; artefacts re-built signed
      (verify non-debug signer cert); checksums published for *that* build
- [ ] **Owner:** initialise git, tag the release commit (e.g. `v1.0.0`)
- [ ] **Owner:** publish website APK page + privacy policy URL
- [x] Smoke test on emulator: fresh install → offline read/bookmark/search,
      audio streaming (see `QA_M6_REPORT.md`)
