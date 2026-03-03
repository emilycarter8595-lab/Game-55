---
name: developer-rules
description: Universal iOS Development Standards (2025 Edition)
---

# Universal iOS Development Standards (2025 Edition)

## 1. Core Stack (iOS 16+)
- **Minimum Target:** iOS 16.0+
- **Devices:** iPhone only (remove iPad/Mac support in build settings).
- **Language:** Swift 5.9+ / Swift 6.0 ready.
- **Life Cycle:** strictly SwiftUI App Life Cycle (`@main`).
- **State Management:** strictly `ObservableObject` with `@Published`.
  - ❌ NEVER use Observation framework (`@Observable`).
  - ✅ USE `@StateObject` in root and `@EnvironmentObject` for injection.
- **Navigation:** `NavigationStack` with value-based routing. Custom TabBar is allowed when matching Figma design.
- **Architecture:** Feature-Sliced Design (FSD). No Storyboards.
- **Point of Entry:** `@main` struct must be clean. No managers or business logic initializations in the `App` struct. Move logic to a root `ContentView`.

## 2. UI/UX & Design System
- **Fidelity:** Match Figma pixel-perfectly. Use tokens from `Shared/UI/DesignSystem`.
- **Fonts:** Manual registration via CoreText. Use PostScript names (e.g., `Inter18pt-Regular`).
- **App Icon:** Single Size (1024pt) only. MUST include Dark and Tinted layers in `Assets.xcassets`. High resolution only.
- **Adaptivity:** 
  - ALWAYS wrap overflowing content in `ScrollView`.
  - Support iPhone SE (smallest device). No essential content cut-off.
  - Onboarding: ❌ NO `.scaleToFill()`. Use `.resizable().scaledToFit()`.
- **Inputs:** Use `@FocusState`. Handle keyboard dismissal via "Done" button or tap/swipe gestures.
- **States:** Implement `ContentUnavailableView` for empty states.
- **Previews:** Always include `#Preview` providers for views.

## 3. Concurrency & Quality
- **Async/Await:** Use `async/await`, `Task`, `Actor`.
  - ❌ NO GCD (`DispatchQueue`) or completion handlers.
- **MainActor:** Use `@MainActor` only when needed for explicit thread safety (e.g., async callbacks updating UI).
- **Race Conditions:** Add 100ms delay to rapid-fire actions (delete/archive).
- **Safety:** Never use force unwrap (`!`). Use typed `throws` where possible.
- **Clean Code:** No emoji in code. No legacy `Info.plist` or `AppIcon` copying.
- **Project Structure:** Use modern Xcode template (no Storyboards, minimal `Info.plist`).

## 4. Point of Entry & Global Logic
- **Clean Entry:** `@main` struct must contain ONLY `WindowGroup` and basic environment injections.
  - No logic in `init()`, no `@State` or `@StateObject` managing business logic flow.
- **Splash Integration:** Provide `SplashView` component, but do not trigger it automatically with timers or fake states. Let the user/root view handle the transition based on real data readiness.
- **Dynamic Updates:** All statistics and lists must update reactively. Use `@Published` and `ObservableObject` properly so changes in model are immediately visible in UI.
- **Greetings:** If the app uses "Good Morning", use `Calendar` to check the time or keep it neutral ("Welcome").

## 5. Audio-Specific Rules
- **Background Modes:** IF the app plays audio, you MUST enable "Audio, AirPlay, and Picture in Picture" in capabilities and configure `AVAudioSession` for `.playback` mode.
- **Interruption Handling:** Handle interruptions (e.g., phone calls) gracefully.
- **Remote Commands:** Implement `MPRemoteCommandCenter` (Play, Pause, Next/Prev) for Lock Screen controls.

## 6. Critical UX Patterns
- **Scrolling vs. Gestures:** NEVER let custom gestures (like swipe-to-like) block vertical scrolling. Use `.simultaneousGesture` or `.highPriorityGesture` with careful axis checks.
- **Sliders & Inputs:** Sliders controlling active playback/timers MUST update the model and UI in real-time (`onChange`), not just on release.
- **Scroll on Small Screens:** ALWAYS verify that content fits on iPhone SE. If unsure, wrap in `ScrollView`.

## 7. Data Persistence
- **User Preferences:** Favorites, Settings, and toggle states MUST persist between app launches (use `UserDefaults` or FileSystem).
- **Session State:** If the user leaves the app (background) and returns, the state (Playing vs Paused) should be consistent.


## 8. Pre-Flight Checklist
1. `ObservableObject` used and UI updates dynamically?
2. Swift 5.9+ and iOS 16.0+ set?
3. No fake loading/delays? SplashView exists but logic is manual?
4. Content scrolls properly on iPhone SE?
5. AppIcon has Dark/Tinted layers and high resolution?
6. Point of entry (`@main`) is clean of logic?
7. No user-specific data in Git (`xcuserdata`, `xcshareddata`)?
8. **Audio:** Background mode enabled? Remote commands work?
9. **Persistence:** Favorites/Settings saved after restart?
10. **Gestures:** Can you scroll vertically while swiping horizontally?

## 9. Project Structure (Standardized FSD)
Every project must strictly follow this folder hierarchy:
- **`App/`**: Entry point and global navigation container.
    - `[ProjectName]App.swift` (contains `@main`)
    - `MainTabView.swift` (root TabView container, previously ContentView)
    - `Router.swift` (navigation logic)
- **`Features/`**: Functional modules organized by feature.
    - `[FeatureName]/`
        - `Views/` (UI screens and large components)
        - `ViewModels/` (business logic for the feature)
- **`Shared/`**: Global reusable components and logic.
    - `Models/` (shared data structures)
    - `Services/` (storage, API, managers)
    - `UI/` (DesignSystem, common components)
- **`Resources/`**: Static assets.
    - `Fonts/` (custom font files)
    - `Assets.xcassets` (images, icons)

## 7. Git & Deployment Standards
- **Clean Repository:** Before pushing, ensure the repository contains ONLY project-related files.
- **Stealth Mode:** Use `.git/info/exclude` instead of `.gitignore` to hide development documentation (PRDs, Figma links, internal instructions) and Cursor rules. This keeps the public `.gitignore` clean and prevents anyone from seeing what internal files were used during development.
- **Mandatory Exclusions (Local):**
  - `.cursor/` and all `.mdc` files
  - Technical requirements (ТЗ), PDFs, Word docs
  - Figma links and reference screenshots
  - `ASSETS_LOADING_PLAN.md` and `FigmaCode/`
- **Standard .gitignore:** Use ONLY for common build/system artifacts (Xcode build folders, `.DS_Store`, `xcuserdata`).
