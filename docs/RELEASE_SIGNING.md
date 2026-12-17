# Release Signing Runbook (Android)

Owner-only procedure. **No keystore, password, or certificate in this
repository — ever.** `.gitignore` already excludes `*.jks`, `*.keystore`,
and `key.properties` (root + `android/.gitignore`).

Current state (2026-12-17): signing is wired in
`android/app/build.gradle.kts`. With no `android/key.properties` present,
release builds fall back to the **debug key** (verified: signer
`CN=Android Debug`) — those artefacts are for QA only and must never be
published. A public release requires the steps below, done by the
product owner.

## 1. Before generating anything: confirm the application ID

`applicationId = com.quranandsunnah.companion` (also
`AppConfig.applicationId`). On Google Play this ID is permanent for the
listing. Confirm the `quranandsunnah.com` domain (or chosen namespace)
is actually controlled by the project before the first public upload;
changing it later means a new listing.

## 2. Generate the release keystore (once, owner machine)

Using the JDK bundled with Android Studio on this machine
(`C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe`), or any
JDK 17+ `keytool`:

```bat
keytool -genkeypair -v -keystore upload-keystore.jks -keyalg RSA
  -keysize 2048 -validity 10000 -alias upload
```

- Store `upload-keystore.jks` **outside the repo** (e.g. encrypted backup
  drive + password manager). Losing it means losing the ability to update
  the Play listing (Google Play App Signing can help only if enrolled
  before loss — enroll at first upload).
- Remember: keystore password, key password, alias (`upload`).

## 3. Create `android/key.properties` (local only, gitignored)

```properties
storePassword=<keystore password>
keyPassword=<key password>
keyAlias=upload
storeFile=../upload-keystore.jks
```

`storeFile` is relative to `android/app/`. Adjust the path to wherever
the keystore actually lives; never copy it into the repo tree.

## 4. Build signed artefacts

```bat
set JAVA_TOOL_OPTIONS=-Djava.net.preferIPv4Stack=true
flutter build apk --release
flutter build appbundle --release
```

Verify the signer is **not** the debug certificate:

```bat
%ANDROID_SDK%\build-tools\34.0.0\apksigner.bat verify --print-certs ^
  build\app\outputs\flutter-apk\app-release.apk
:: Signer DN must be your key's DN, never "CN=Android Debug".
```

## 5. Custody rules

- Passwords only in the owner's password manager; never in chat, commits,
  or CI logs. CI (if adopted later) injects via secret files, not env text.
- Back up the keystore encrypted, in two locations. Test restore once.
- Rotate only by generating a new key and (for Play) requesting a key
  rotation in Play Console before it expires/is lost.

## 6. Version bumps

Single source: `version:` in `pubspec.yaml` (`x.y.z+build`). Mirror it in
`AppConfig.appVersion` (`lib/app/configuration/app_config.dart`) — there
is a comment cross-linking the two. Record each public build in
`docs/releases/<version>.md` with SHA-256 checksums (see `1.0.0.md`).
