# ADR 0002: Tag-Driven Automated Releases vs Release-Please

## Status
Accepted

## Context
Primal requires a fully automated, reproducible, and secure Android release pipeline on GitHub Actions that compiles, signs, verifies, and publishes universal APKs, split-per-ABI APKs, and Google Play AABs.

## Decision
We adopt a **Tag-Driven Release Pipeline** triggered exclusively by SemVer Git tags matching `v<MAJOR>.<MINOR>.<PATCH>` (or prerelease suffixes like `-alpha.N`, `-rc.N`).

### Rationale
1. **Security Isolation**: Keystore secrets (`ANDROID_KEYSTORE_BASE64`, passwords) are strictly locked behind an isolated GitHub Environment (`environment: release`) that only executes on protected tags.
2. **Deterministic Version Codes**: `tools/semver.py` programmatically derives the integer `versionCode` ($M \times 1,000,000 + m \times 10,000 + p \times 100 + \text{pre}$) ensuring mathematical monotonicity.
3. **Automated Verification**: Before any release artifact is published, the pipeline runs `apksigner verify` and `aapt2 dump badging` to assert that `android.permission.INTERNET` is NEVER declared.
4. **F-Droid Compatibility**: The repository maintains clean fastlane metadata and FOSS dependencies, enabling community distribution without proprietary build systems.
