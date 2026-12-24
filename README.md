# Calories Burnt Estimator

An offline-first Flutter health tracker that combines live movement tracking with personalized MET-based calorie estimates. It is designed for simple daily use without costly wearables or an account.

**Live web demo:** [calories-estimator.appwrite.network](https://calories-estimator.appwrite.network) — demo-mode build in the browser, no account needed.

The current interface uses a calm offline health-coach design system: light sage surfaces, glanceable progress rings, compact metric cards, warm coral calorie accents and cyan GPS evidence. Privacy is communicated as a product behavior — local persistence — rather than as a decorative banner.

## Overview

The app combines profile inputs (age, gender, height, weight, activity level and goal) with either live walk tracking or manually logged activities. It calculates BMR, TDEE, BMI and calorie burn locally, then keeps the activity history on the device.

## Features

- **Live activity tracking**: countdown start, elapsed time, step count, pace, calories and live map path
- **Automatic session saving**: stopping a live walk stores it in activity history with step-count evidence
- **Manual MET logger**: log walking, running, cycling, yoga or hiking with duration and a personalized calorie preview
- **Health metrics**: dashboard shows BMR, TDEE, BMI category, daily calorie goal, today and seven-day burn totals
- **Weekly activity trend**: compact seven-day bar chart summarizes local calorie history
- **Daily step goal**: editable goal with visible progress while tracking
- **Offline-first history**: profile, activities, daily goal and GPS path points persist locally with SharedPreferences
- **Local erasure control**: Settings can erase profile, activity, goal and GPS-path evidence from this device after exact-scope confirmation
- **Responsive health-dashboard layout**: profile setup, glanceable daily status, adjacent live controls, weekly output, compact map evidence, history and settings adapt across phone, desktop and short landscape review windows

## Project structure

```
lib/
├── models/
│   ├── activity.dart       # Activity model, MET calculation and predefined activities
│   ├── path_point.dart     # Serializable GPS path point
│   └── user.dart           # User profile and BMR/TDEE/BMI calculations
├── providers/
│   ├── activity_provider.dart  # Activities, goals, tracking state and persistence
│   └── user_provider.dart      # Profile persistence
├── screens/
│   └── home_screen.dart        # Profile setup, dashboard, settings and map UI
├── services/
│   ├── activity_recorder_service.dart  # Pedometer/GPS/IMU recording plus explicit demo mode
│   └── local_storage_service.dart      # SharedPreferences persistence
└── utils/
    ├── app_theme.dart            # Material theme
    └── health_theme.dart         # Health-product colors, cards and small primitives
```

## Dependencies

Core dependencies are limited to the packages the app uses: Provider, SharedPreferences, Geolocator, Pedometer, Permission Handler, Sensors Plus, Flutter Map, latlong2, Connectivity Plus and Google Fonts.

## Getting started

```bash
git clone https://github.com/srikrishnadeveloper/Calories-Burnt-Estimator.git
cd Calories-Burnt-Estimator
flutter pub get
flutter run
```

### Demo web build

For screenshots, design review, or portfolio walkthroughs, build the explicit demo mode:

```bash
flutter build web --dart-define=CALORIES_DEMO=true
```

Demo mode seeds four clearly marked prior-week baseline activities on first launch, then simulates a short walking session after the user creates a profile and starts tracking, so web captures can show the weekly trend, changing steps, calories, pace, and the live map path without device motion sensors. Stopping that demo session exercises the same save-to-history path as a real walk. Leave `CALORIES_DEMO` unset for normal tracking.

## Calculation methods

### BMR/TDEE

The **Mifflin-St Jeor equation** is used for BMR:

- Men: `BMR = (10 × weight) + (6.25 × height) - (5 × age) + 5`
- Women: `BMR = (10 × weight) + (6.25 × height) - (5 × age) - 161`

TDEE is calculated by multiplying BMR with the selected activity-level multiplier. The daily target then applies the selected weight goal adjustment.

### Activity-based MET estimation

For manually logged activities:

`Calories ≈ MET × weight(kg) × duration(hours)`

Live walking uses a lightweight steps-and-body-weight estimate while tracking. When the session stops, the measured live calorie estimate is stored with the activity; duration and MET metadata remain visible for transparency.

### Supported activity entries

The current predefined manual logger supports walking, running, cycling, yoga and hiking. Live tracking currently saves a tracked walk. The model is extensible for additional activities.

## Data and privacy

The app has no backend account system. Profile data, activities, daily goals and stored path points remain in device-local storage. The map tiles require internet access, but profile creation, tracking state, calorie calculations and activity history are local. Settings includes **Erase local data**, which removes profile/body measurements, saved activities, the daily step goal and stored GPS paths from this device after exact-scope confirmation. In explicit demo mode, a small non-health preference prevents demo baseline entries from silently reappearing after that deliberate erase; unrelated local preferences are not touched.

## Testing

```bash
flutter test
```

The regression suite covers first-run profile setup rendering, the offline proof markers, and verifies that manual MET activities persist locally and roll into daily/weekly totals.

## Future enhancements

- [ ] Weekly/monthly charts and richer analytics
- [ ] Additional sensor-based activity types
- [ ] Workout plans and routines
- [ ] Optional wearable integrations
- [ ] Optional cloud sync with explicit user consent
- [ ] On-device real-time activity detection and classification

See `PRESENTATION.md` for the original presentation/deep-dive material.
