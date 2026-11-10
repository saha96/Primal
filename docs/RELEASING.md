# 🚀 Primal: Release Guide & Keystore Automation

This document outlines the exact cryptographic signing configuration and workflow required to trigger automated GitHub Releases.

---

## 1. Keystore Generation (One-Time Setup)

To generate the Android signing keystore locally:

```bash
keytool -genkey -v \
  -keystore primal-release.jks \
  -alias primal \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -dname "CN=Primal, OU=Engineering, O=FOSS, C=US"
```

Encode the generated keystore file to base64:

```bash
# On Linux / macOS:
base64 -w0 primal-release.jks > keystore_base64.txt

# On Windows (PowerShell):
[Convert]::ToBase64String([IO.File]::ReadAllBytes("primal-release.jks")) | Out-File -Encoding ascii keystore_base64.txt
```

---

## 2. GitHub Secrets Configuration

Add the following Repository / Environment Secrets in **Settings > Secrets and variables > Actions** (configured for the `release` environment):

| Secret Name | Value Description |
| :--- | :--- |
| `ANDROID_KEYSTORE_BASE64` | The complete base64 string from `keystore_base64.txt` |
| `ANDROID_KEYSTORE_PASSWORD`| Keystore password |
| `ANDROID_KEY_ALIAS` | `primal` |
| `ANDROID_KEY_PASSWORD` | Key password |

---

## 3. Triggering a Release

Releases are triggered automatically by pushing a semantic version tag:

```bash
# For a release candidate:
git tag -a v0.1.0-rc.1 -m "release: v0.1.0-rc.1"
git push origin v0.1.0-rc.1

# For a stable production release:
git tag -a v1.0.0 -m "release: v1.0.0"
git push origin v1.0.0
```

### Automated Pipeline Actions:
1. Validates SemVer with `tools/semver.py`.
2. Runs the full test suite across all packages.
3. Builds release APKs (`universal`, `armeabi-v7a`, `arm64-v8a`, `x86_64`) and `appbundle` (.aab).
4. Verifies signatures with `apksigner`.
5. Asserts that `android.permission.INTERNET` is absent via `aapt2`.
6. Computes `SHA256SUMS`.
7. Attaches build provenance and publishes the GitHub Release.
