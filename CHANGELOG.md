# Changelog

All notable changes to **Kanso** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Phase 0 project scaffolding for **Kanso** (`com.rasesh.kanso`).
- Original **Kanso Dark Pastel** Material 3 theme and color tokens.
- Adaptive 4-tab navigation shell (`Habits`, `Ideas`, `Journal`, `Analytics`) using `go_router`.
- Android 17 (API level 37) Gradle configuration (`compileSdk = 37`, `targetSdk = 37`, `minSdk = 24`) with predictive back enabled.
- GitHub Actions CI workflow (`.github/workflows/ci.yml`) for formatting, static analysis, and unit/widget tests.
- GitHub Actions Android release pipeline (`.github/workflows/android-build.yml`) for cloud `.apk` and `.aab` builds without Android Studio.

## [0.0.1] - 2026-11-28

### Added
- Complete phased roadmap and zero-Android-Studio developer guide (`ROADMAP_AND_GUIDE.md`).
- Living project overview (`README.md`).
