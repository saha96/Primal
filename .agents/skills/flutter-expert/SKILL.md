---
name: flutter-expert
description: "Build robust, 60/120fps production Flutter applications using Riverpod, clean UI/state separation, CustomPainter vector graphics, and accessible localization."
risk: safe
source: community
date_added: "2026-11-10"
---

# Flutter Expert

Expert guidance for architecting performant, maintainable, and offline-first Flutter mobile applications.

## Key Principles

1. **Unidirectional Data Flow & State Management**:
   - Use Riverpod (`Notifier` / `AsyncNotifier`) for application state.
   - Separate game simulation state (pure Dart domain) from presentation state (animation queues, sound triggers, UI overlays).
   - The UI is a pure projection of the engine state; animation queues consume events sequentially and NEVER influence simulation logic.

2. **Performance & Rendering Optimization**:
   - Aim for consistent 60fps on low-end devices and 120fps on high-refresh displays.
   - Use `const` constructors aggressively to prevent unnecessary widget rebuilds.
   - Keep widget build methods pure and free of side effects.
   - For custom tile rendering, implement `CustomPainter` with `shouldRepaint` optimization, or delegate to Flame when handling particle cascades.

3. **Accessibility & Sensory Polish**:
   - Provide visual alternatives for all color-coded gameplay elements (e.g. unique geometric glyphs/patterns per prime alongside colorblind-safe palettes).
   - Support `MediaQuery.of(context).disableAnimations` with a user-facing reduced-motion setting.
   - Ensure all touchable elements meet the minimum 48x48dp target.
   - Implement light, crisp haptic feedback via `HapticFeedback.lightImpact()` on chain reaction pops.

4. **Bi-directional Internationalization (i18n)**:
   - Use Flutter's native ARB-based localization (`flutter_localizations`, `intl`).
   - Support English (`en`) and Persian (`fa`).
   - Ensure layouts are RTL-safe (`Directionality`, `start`/`end` alignment instead of hardcoded `left`/`right`).

5. **Offline & Privacy-First Security**:
   - The release application must NOT request `android.permission.INTERNET`.
   - No external network trackers, ad SDKs, or third-party analytics.
   - Local state persistence handled strictly via `shared_preferences` abstracted behind a domain storage interface.
