# Calories Burnt Estimator — Project Presentation

A concise-yet-deep walkthrough for engineers and presenters. Use this to understand the product, its architecture, and how to demo it with confidence.

---

## Table of contents

1. Executive summary
2. What problem we solve
3. Target users and key scenarios
4. Live demo script (3–5 minutes)
5. Architecture overview
6. Domain models and calculations
7. State management and flows
8. Storage and persistence
9. Permissions, privacy, and security
10. UI overview
11. Build, run, and troubleshooting
12. Testing strategy
13. Performance and battery notes
14. Roadmap and future work
15. Appendix (APIs, files, dependencies)

---

## 1) Executive summary

Calories Burnt Estimator is a lightweight Flutter app that helps users estimate and track calories burned during daily activity and workouts. It combines:

- A personal profile (age, gender, height, weight, activity level, goal)
- Activity entries with MET-based estimates
- Optional live tracking using phone sensors (steps, pace, and path)
- Local-first persistence and an approachable UI

Primary platform: Android. Works offline. Built with Provider for state and SharedPreferences for persistence.

---

## 2) What problem we solve

Many users want actionable calorie insights without needing wearables or subscriptions. Most calculators are either too generic or too complex. This app balances accuracy and simplicity:

- Personalized estimates via BMR/TDEE and MET formulas
- Live step-count and pace to give instant feedback
- Clear goals and daily summaries

Outcome: Better awareness of daily energy expenditure and encouragement to stay active.

---

## 3) Target users and key scenarios

- Fitness beginners: quickly see calories for basic activities (walking, running, cycling)
- Busy professionals: log activities fast; check progress at a glance
- Outdoor enthusiasts: optionally track a path and pace for walks/hikes

Top scenarios:
- Create profile → see daily goal → record or track activities → view daily calories
- Start/stop live tracking with a short safety countdown; watch steps, pace, and path
- Check About to view simple storage stats (sanity check and transparency)

---

## 4) Live demo script (3–5 minutes)

1) Launch app: if no profile, you’ll see profile setup. Enter name, age, gender, weight (kg), height (cm), activity level, and goal. Save profile.
2) Home dashboard:
   - “Today overview” shows daily goal (from TDEE/goal) and Today’s calories.
   - Live stats card: steps, pace, and calories while tracking.
   - Start tracking button: triggers a brief countdown, then live updates begin.
   - Live map card: blue dot for current location; path lines after warm-up while moving.
3) Long-press an activity in the list to delete it. Pull to refresh to reload state.
4) Settings → Edit Profile to adjust details; About shows storage stats.

Notes for presenters:
- First run may request Activity Recognition and Location permissions.
- Location warm-up takes ~5 seconds before path recording begins.

---

## 5) Architecture overview

Layers and responsibilities:

- UI (screens): `HomeScreen`, settings, profile setup
- State (providers): `UserProvider`, `ActivityProvider`
- Services: `ActivityRecorderService` (sensors), `LocalStorageService` (persistence)
- Models: `User`, `Activity`, `PathPoint`

High-level diagram:

```
          ┌────────────────────┐
          │      Screens       │  ← MaterialApp, Home, Settings, Profile
          └─────────┬──────────┘
                    │  (Provider)
        ┌───────────▼───────────┐
        │       Providers       │  UserProvider, ActivityProvider
        └───────┬─────────┬─────┘
                │         │
     ┌──────────▼───┐   ┌─▼───────────────────┐
     │ LocalStorage │   │ ActivityRecorderSvc │
     │ SharedPrefs  │   │ pedometer + geoloc. │
     └──────────────┘   └─────────────────────┘
                │                │
            ┌───▼───┐        ┌───▼───┐
            │Models │        │Sensors│
            └───────┘        └───────┘
```

Key packages: provider, shared_preferences, geolocator, pedometer, sensors_plus, flutter_map, permission_handler.

---

## 6) Domain models and calculations

User (`lib/models/user.dart`):
- Fields: id, name, age, gender, weight (kg), height (cm), activityLevel, goal
- BMR (Mifflin–St Jeor):
  - Male: 10w + 6.25h – 5a + 5
  - Female: 10w + 6.25h – 5a – 161
- TDEE: BMR × activityLevel.multiplier
- Daily calorie goal: TDEE + goal.calorieAdjustment
- BMI and category helpers

Activity (`lib/models/activity.dart`):
- Fields: id, name, metValue, type, icon (emoji), date, duration (min), userWeight (kg), caloriesBurnt, notes
- MET calories: MET × weight(kg) × duration(hours)
- JSON serialization for persistence
- Includes a small set of predefined examples for UI

PathPoint (`lib/models/path_point.dart`): lat, lon, timestamp; JSON helpers.

Step-based calorie heuristic (live stats): ≈ 0.04 kcal/step at 70kg, scaled linearly by user weight.

---

## 7) State management and flows

Providers
- `UserProvider`: load/save profile; exposes `user` and `hasUser`.
- `ActivityProvider`: holds activities, live metrics (steps, pace, kcal), countdown and elapsed timers, and recorded path (via `ActivityRecorderService`).

Core flows
1. App start → `UserProvider.init()` and `ActivityProvider.init()`
2. If no user → show profile setup; else → dashboard
3. Start tracking → (optional) countdown → `ActivityRecorderService.start(user)`
4. Warm-up (≈5s) to lock a precise location; IMU/steps set “moving” state
5. While moving: record path points, compute pace; periodically persist recent points
6. Stop tracking: cancel streams/timers; reset live-only counters

ASCII flow for tracking start:

```
[Start] -> Request permissions -> Prime location -> Warm-up 5s
   -> Subscribe sensors -> if moving -> append path & compute pace
   -> UI listens to streams and updates live cards
```

---

## 8) Storage and persistence (`LocalStorageService`)

- Backend: SharedPreferences
- Keys:
  - `user_profile` → serialized `User`
  - `activities` → JSON array of `Activity`
  - `daily_steps_goal` → int (default 10,000)
  - `path_yyyymmdd` → JSON array of `PathPoint`
- Utilities: storage stats (for About), dummy data inserter, per-day path listing, clear helpers

---

## 9) Permissions, privacy, and security

Permissions (Android):
- Activity Recognition: step counting (pedometer)
- Location (While in use or Always): live position, pace, and path

Privacy principles:
- Local-only by default; no cloud sync
- Minimal personal data (name, biometrics for calculations)
- Easy data reset via service helpers (clearAllData)

Security notes:
- No secrets stored; SharedPreferences for non-sensitive data
- Consider encrypting at-rest data if requirements change

---

## 10) UI overview

Home (Dashboard):
- Summary card (daily goal vs. today)
- Live stats (steps, calories, pace) and elapsed timer block
- Start/Stop tracking button with countdown overlay
- Live map card (current location, recorded path when moving)
- Activity list (cards; long-press to delete)

Settings:
- Edit Profile (reuses profile setup form)
- About (app info + storage stats + licenses)

Profile Setup:
- Validations, dropdowns for gender/activity level/goal; friendly defaults

---

## 11) Build, run, and troubleshooting

Prereqs:
- Flutter SDK 3.x, Android SDK, device or emulator

Basic steps:
1) `flutter pub get`
2) `flutter run` (select your Android device)

Troubleshooting:
- Permissions: accept activity recognition and location prompts
- No map tiles: ensure internet or adjust map configuration for offline tiles
- Sensors not updating: some emulators don’t emulate steps/IMU—prefer a real device
- OneDrive/AV file locks: close previewers that might lock build artifacts

---

## 12) Testing strategy

Levels:
- Unit: models (BMR/TDEE/BMI, MET calc), storage serialization
- Provider: state transitions (start/stop tracking, countdown, goals)
- Widget: form validations, dashboard renders with/without user

Running tests: `flutter test`

---

## 13) Performance and battery notes

- Location stream uses best-for-navigation accuracy; consider tuning for battery
- IMU merge logic reduces false positives when stationary
- Path persistence batches every ~10 points to amortize I/O
- Avoid long background tracking until a background mode strategy is defined

---

## 14) Roadmap and future work

- Rich charts (weekly/monthly trends) and goals
- Advanced activity catalog (MET database), intensity levels
- Wearable integrations; Health Connect/HealthKit import
- Nutrition and macros pairing
- Cloud sync with privacy controls
- Background tracking modes and notifications
- On-device activity classification (ML) and smarter kcal estimates

---

## 15) Appendix

Key files
- `lib/main.dart` — app entry, Provider wiring, themes
- `lib/providers/user_provider.dart` — profile load/save
- `lib/providers/activity_provider.dart` — activities, live metrics, timers
- `lib/services/activity_recorder_service.dart` — pedometer + geolocator + IMU
- `lib/services/local_storage_service.dart` — SharedPreferences, keys, helpers
- `lib/models/*` — `User`, `Activity`, `PathPoint`
- `lib/screens/home_screen.dart` — dashboard, settings, profile setup

Provider API quick notes
- `ActivityProvider`
  - Streams exposed via service: steps (int), calories (double), pace (m/s)
  - State: `isTracking`, `liveSteps`, `liveCalories`, `livePace`, `elapsedSeconds`, `path`
  - Actions: `init()`, `beginStartCountdown()`, `cancelCountdown()`, `startAutoTracking()`, `stopAutoTracking()`, `setDailyGoal()`, `add()`, `remove()`, `clearPath()`
- `UserProvider`
  - State: `user`, `hasUser`
  - Actions: `init()`, `setUser()`

Dependencies (selected)
- provider, shared_preferences, geolocator, pedometer, sensors_plus, flutter_map, permission_handler, intl, uuid, fl_chart

Glossary
- BMR: Basal Metabolic Rate
- TDEE: Total Daily Energy Expenditure
- MET: Metabolic Equivalent of Task
- IMU: Inertial Measurement Unit (accelerometer + gyroscope)

---

Presentation tips
- Keep the demo moving; highlight countdown, live steps, and map updates
- Emphasize local-first privacy and the clear upgrade path (wearables, ML, cloud sync)
- If sensors are unavailable, use profile + static activities to showcase calculations

---

## 16) Personas and user journeys

Primary personas
- Beginner Mover (Ages 18–35): wants simple goals and quick wins. Prioritizes ease-of-use and immediate feedback.
- Busy Professional (Ages 25–45): time-poor, needs a fast logbook and reminders. Prefers defaults and automation.
- Outdoor Walker (Ages 30–60): values live map and path history. Battery sensitivity and offline behavior matter.

End-to-end journey
1) Install → Onboarding (permissions explained humanly)
2) Create Profile → Tailored goal computed (TDEE + goal adjustment)
3) Daily loop → Track short walks or log manual activities
4) Weekly reflection → Review totals (future charts) and adjust goals
5) Long-term → Export/share summaries (future enhancement)

Success metrics (what “good” looks like)
- D1 activation: completes profile and tracks/logs ≥1 activity
- 7-day retention: returns to open app ≥3 days in a week
- Goal adherence: achieves daily calorie goal ≥40% of days
- Friction: <2% crash rate, <1% permission confusion reported

---

## 17) Competitive landscape (short)

- Heavyweight trackers (Google Fit, Samsung Health): powerful but complex; rely on ecosystem pairing.
- Wearable-first apps (Fitbit, Garmin): accurate but require device and account.
- Calorie calculators (web tools): not personalized, no history or live feedback.

Positioning: lightweight, local-first, fast feedback, easy to extend.

---

## 18) Detailed data flows and sequences

Activity logging (manual)
```
User → UI form → validate → Activity.create() (MET calc) → ActivityProvider.add()
    → LocalStorageService.saveActivity() → SharedPreferences[activities]
    → UI refreshes list (Provider notifyListeners)
```

Live tracking start
```
Tap Start → ActivityProvider.beginStartCountdown()
  → Countdown overlay ticks → on 0: startAutoTracking(user)
    → ActivityRecorderService.start(user)
      → Request permissions → Prime location
      → Sub to pedometer + geolocator + IMU
      → Warm-up 5s buffer → choose best accuracy point → record path when moving
      → Streams emit steps/kcal/pace/currentPosition → Provider notifies UI
```

Persist path points (batching)
```
Geolocator stream → Provider tail-samples every ~10 updates
  → PathPoint JSON append → SharedPreferences[path_yyyymmdd]
```

---

## 19) Storage schema and key conventions

SharedPreferences keys
- `user_profile` → JSON of User
- `activities` → JSON array of Activity objects (ordered append)
- `daily_steps_goal` → int
- `path_yyyymmdd` → JSON array of PathPoint objects

Serialization contracts
- DateTimes use ISO-8601 strings
- Doubles stored as numbers; enums stored by `.name`

Migration notes (future)
- If schema evolves, introduce `version` in payloads with migration helpers.

---

## 20) Failure modes and edge cases

Permissions
- User denies activity recognition → live steps remain 0; still allow manual logging.
- User denies location → show map with current position only if available; suppress path.

Sensors
- Emulator without pedometer → no steps; present graceful empty states.
- GPS jitter → warm-up buffer picks most accurate point; ignore stationary noise.

Data
- Corrupt JSON in SharedPreferences → catch/skip item; keep app usable; surface reset option (About in future).
- Large activity list → lazy render via ListView; consider pagination/export later.

---

## 21) Accessibility and inclusivity

- Text sizes respect device settings; use scalable text widgets.
- Color contrast: ensure primary/secondary meet WCAG AA where possible.
- Touch targets ≥ 44×44 dp; buttons have clear labels and icons.
- Motion sensitivity: avoid flashy animations; countdown is subtle.
- Language: simple copy; support i18n/l10n (future `flutter_localizations`).

---

## 22) Internationalization (i18n) plan

- Introduce `flutter_localizations` and arb files for strings.
- Date/number formatting via `intl` (already present).
- Right-to-left support via Material/Directionality.

---

## 23) Security and privacy threat model (lite)

Assets at risk
- Personal metrics (age, weight, height), activity history, location path.

Threats and mitigations
- Device compromise → Data is local; suggest enabling device PIN/biometrics.
- Shoulder-surfing → Keep sensitive numbers minimal on screen; use friendly ranges.
- Backup/Cloud (OS-level) → Document that SharedPreferences may be backed up; offer opt-out toggle (future).
- Data export → When added, encrypt files at rest and require explicit user action.

---

## 24) Performance budgets and profiling plan

Budgets
- Cold start < 1.2s on mid-tier device
- Frame jank < 1% during scrolling
- CPU average < 8% when idle; < 18% during tracking
- Battery: < 5% per hour during active outdoor tracking

Profiling
- Use Flutter DevTools (CPU, memory, frame rasterization)
- Simulate long sessions; sample metrics and log key intervals
- Throttle location update rates if battery rises above threshold (future dynamic policy)

---

## 25) Observability (logs, analytics) — opt-in

Current
- Minimal console logging in debug only.

Planned (user opt-in)
- Event logs: start/stop, permission changes, crash traces
- Privacy-first analytics: daily active usage, feature adoption
- Exportable diagnostics bundle for support (no PII by default)

---

## 26) CI/CD and release process (proposal)

Branching
- `main` (protected), `feature/*`, `fix/*`

Checks
- Static analysis: `flutter analyze`
- Tests: `flutter test`
- Formatting: `dart format --output=none --set-exit-if-changed .`

Builds
- GitHub Actions workflow: build Android debug on PR; sign release on tag
- Versioning: `x.y.z+build` with CHANGELOG.md

Releases
- Internal testing via APK on Firebase App Distribution or GitHub Releases
- Promote to Play Store when stable

---

## 27) Code quality checklist

- Clear separation of UI, providers, and services
- No business logic in widgets beyond composition
- Error states handled (null checks, permission denials)
- Meaningful names and docs for public methods
- Unit tests for calculations; widget tests for forms and dashboard
- Avoid premature optimization; measure first

---

## 28) Testing matrix (suggested)

Unit
- User: BMR, TDEE, BMI, category
- Activity: MET calories; JSON roundtrip
- LocalStorageService: keys behavior; corrupt data handling

Widget
- Profile form: validations and submission
- Dashboard: empty vs. populated activities
- Countdown overlay visibility

Integration (device)
- Permissions: grant/deny paths
- Live tracking: steps and path accumulation; stop/reset behavior

---

## 29) Troubleshooting playbook

Build issues
- “No pubspec.yaml” → ensure you’re in `calories_burnt_estimator/` directory.
- Gradle or SDK errors → open Android Studio, let it sync; verify Java/Gradle versions.

Runtime
- Steps not updating → real device recommended; emulator often lacks pedometer.
- Map not centering → location permission; check device location settings.
- High battery use → lower accuracy or distanceFilter (future setting).

Data
- Reset data by clearing app storage (system settings) or adding a reset button (future).

---

## 30) Known limitations

- No background tracking service yet
- No cloud sync or multi-device merge
- Basic charts only (future rich analytics)
- Pedometer precision varies across devices/vendors

---

## 31) Visual style and UX copy guide (short)

Tone
- Friendly, concise, action-oriented. Avoid jargon in UI.

Components
- Cards for summaries, Lists for history, Filled buttons for primary actions
- Chips for quick facts (goal/today)

Copy examples
- Button: “Start tracking”, “Save profile”
- Snackbar: “Profile saved”

---

## 32) Example Q&A for presentations

Q: How accurate is it without a wearable?
A: Activity MET + user profile provides good estimates; steps and pace improve feedback. Wearable integrations are on the roadmap.

Q: What about privacy?
A: Local-first by default; no external servers. Future sync will be opt-in with clear privacy controls.

Q: Battery drain while tracking?
A: Tuned for responsiveness; can lower location accuracy/distance filter in future settings if needed.

Q: Can I export my data?
A: Not yet; planned CSV/JSON export with selective ranges.

---

## 33) References

- Mifflin MD, St Jeor ST, et al. A new predictive equation for resting energy expenditure. AJCN 1990.
- Ainsworth BE, et al. Compendium of Physical Activities: MET intensities.
- Flutter docs: Provider, Geolocator, Sensors Plus, Pedometer, Shared Preferences.
