---
name: android-ci-cd-release
description: "Configure GitHub Actions workflows for automated Android/Flutter builds, SemVer parsing, Keystore signing, permissions assertion with aapt2, and GitHub Releases."
risk: safe
source: community
date_added: "2026-11-10"
---

# Android CI/CD Release Automation

Production patterns for building, testing, signing, and releasing Android/Flutter applications through secure, reproducible GitHub Actions workflows.

## Workflow Structure

1. **Continuous Integration (`ci.yml`)**:
   - Trigger on push and pull requests to `main` / `master`.
   - Core jobs:
     - Code formatting: `dart format --set-exit-if-changed .`
     - Static analysis: `dart analyze --fatal-infos` (enforcing `very_good_analysis`).
     - Test suite with code coverage gating: `dart test --coverage`.
     - App build check: `flutter analyze` and `flutter build apk --debug`.

2. **Automated Release Pipeline (`release.yml`)**:
   - Trigger on pushed SemVer tags (`v<MAJOR>.<MINOR>.<PATCH>` or prerelease tags like `-alpha.N`, `-rc.N`).
   - Pin all GitHub Actions to full 40-character commit SHAs.
   - Use least-privilege `permissions` per job:
     ```yaml
     permissions:
       contents: write
       attestations: write
       id-token: write
     ```
   - Restrict secret access exclusively to an isolated `environment: release`.

3. **Deterministic Versioning via `tools/semver.py`**:
   - Python 3 standard-library-only script to parse Git tags:
     - `versionName`: tag stripped of leading `v` (e.g. `1.2.3`).
     - `versionCode`: $\text{MAJOR} \times 1,000,000 + \text{MINOR} \times 10,000 + \text{PATCH} \times 100 + \text{PRE}$ ($\text{PRE}=99$ for stable releases).

4. **Keystore Signing & Security Assertions**:
   - Keystore decoded from `ANDROID_KEYSTORE_BASE64` secret into `$RUNNER_TEMP` (never written into the git workspace).
   - Generate `key.properties` dynamically during build.
   - Build targets:
     - `flutter build apk --release --split-per-abi`
     - `flutter build apk --release` (Universal APK)
     - `flutter build appbundle --release` (Google Play AAB)
   - **Mandatory Security Check**:
     - Verify APK signatures with `apksigner verify --print-certs`.
     - Run `aapt2 dump badging <apk>` and assert that `android.permission.INTERNET` is NEVER declared.
     - Generate cryptographic checksums: `sha256sum primal-* > SHA256SUMS`.

5. **Release Distribution & Provenance**:
   - Generate automated changelog using `git-cliff` from Conventional Commits.
   - Publish GitHub Release attaching all APKs, AAB, and `SHA256SUMS`.
   - Attach cryptographic build provenance via `actions/attest-build-provenance`.
