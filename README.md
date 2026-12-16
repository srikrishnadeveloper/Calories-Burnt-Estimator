# Calories Burnt Estimator

A Flutter app to accurately estimate calories burned with a clean, scalable architecture. It’s designed to be personalized, offline-first, and easy to use—no costly wearables required.

## Overview

The app addresses gaps in many existing calculators by combining personalized user inputs (age, gender, height, weight) with activity details (type, duration, intensity) to compute calories using scientifically validated methods, including MET values. It works fully offline and is accessible to beginners and fitness enthusiasts alike.

### Why it’s different
- Accurate, personalized estimates using MET + profile parameters
- Works without wearables or internet connectivity
- Simple, intuitive UI suitable for all users
- Local activity history and progress visualization
- Extensible design for future AI-based insights and real-time detection

## Features

- **Activity Tracking**: Log and track various workout activities
- **Calorie Calculation**: Estimate calories burnt based on activity type, duration, and user metrics
- **MET Support**: Uses MET values for activity-based calculations when available
- **User Profiles**: Personalized calorie estimates based on age, weight, height, and activity level
- **Progress Tracking**: View daily, weekly, and monthly calorie burn statistics
- **Notifications**: Reminders for workouts and calorie goal check-ins
- **Data Persistence**: Local storage using SQLite and SharedPreferences
- **Beautiful UI**: Modern Material Design with fitness-inspired color scheme

## Project Structure

```
lib/
├── models/           # Data models
│   ├── activity.dart # Activity and ActivityType models
│   └── user.dart     # User, Gender, ActivityLevel, and Goal models
├── providers/        # State management using Provider
│   ├── activity_provider.dart    # Manages workout activities
│   ├── user_provider.dart        # Manages user data and calculations
│   └── notification_provider.dart # Manages app notifications
├── screens/          # App screens
│   └── home_screen.dart          # Main home screen
├── services/         # Business logic and external services
├── widgets/          # Reusable UI components
├── utils/            # Utility classes and helpers
│   ├── app_colors.dart           # App color palette
│   └── app_theme.dart            # Theme configuration
└── main.dart         # App entry point

assets/
├── images/           # App images and icons
├── data/             # Static data files
└── fonts/            # Custom fonts (Poppins)
```

## Dependencies

### Core Dependencies
- **provider**: State management
- **sqflite**: Local database
- **path**: File path utilities
- **shared_preferences**: Local storage
- **fl_chart**: Charts and graphs
- **flutter_local_notifications**: Local notifications
- **timezone**: Timezone handling
- **intl**: Internationalization
- **uuid**: Unique ID generation

### Development Dependencies
- **flutter_test**: Testing framework
- **flutter_lints**: Code linting

## Getting Started

### Prerequisites
- Flutter SDK (>=3.0.0)
- Dart SDK (>=3.0.0)
- Android Studio / VS Code
- Android SDK / Xcode (for mobile development)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd calories_burnt_estimator
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Demo web build

For screenshots, design review, or portfolio walkthroughs, build the explicit demo mode:

```bash
flutter build web --dart-define=CALORIES_DEMO=true
```

Demo mode simulates a short walking session after the user creates a profile and starts tracking, so web captures can show changing steps, calories, pace, and the live map path without device motion sensors. Leave `CALORIES_DEMO` unset for normal tracking.

## Architecture Overview

### State Management
The app uses the **Provider pattern** for state management with three main providers:

1. **ActivityProvider**: Manages workout activities, calorie calculations, and activity history
2. **UserProvider**: Handles user data, BMR/TDEE calculations, and user preferences
3. **NotificationProvider**: Manages local notifications and reminders

### Data Models

#### Activity Model
- Represents individual workout sessions
- Includes activity type, duration, calories burnt, and metadata
- Supports JSON serialization for data persistence

#### User Model
- Stores user profile information
- Includes age, gender, weight, height, activity level, and fitness goals
- Provides methods for BMR and TDEE calculations

### Theme System
- **Custom Color Palette**: Fitness-inspired colors with primary green, energetic orange, and accent blue
- **Material Design 3**: Modern design system with rounded corners and elevation
- **Dark Mode Support**: Complete dark theme implementation
- **Typography**: Poppins font family for clean, modern appearance

## Key Features Implementation

### Calorie Calculation
The app supports two complementary approaches:

1) Basal/Total Energy Expenditure

The **Mifflin-St Jeor Equation** is used for BMR calculation:
- **Men**: BMR = (10 × weight) + (6.25 × height) - (5 × age) + 5
- **Women**: BMR = (10 × weight) + (6.25 × height) - (5 × age) - 161

TDEE is calculated by multiplying BMR with activity level multipliers.

2) Activity-based (MET) Estimation

For activities with known MET values, calories are estimated using:

Calories ≈ MET × weight(kg) × duration(hours)

This provides activity-specific accuracy and complements sensor-based estimates for steps/pace.

### Activity Types
Supported activities include:
- Running, Walking, Cycling, Swimming
- Gym workouts, Yoga, Dancing
- Sports: Basketball, Soccer, Tennis
- Outdoor: Hiking
- Custom activities

### Notifications
- **Workout Reminders**: Scheduled weekly reminders
- **Calorie Goal Check-ins**: Daily progress reminders
- **Achievement Notifications**: Milestone celebrations

## Development Guidelines

### Code Style
- Follow Flutter/Dart conventions
- Use meaningful variable and function names
- Add comprehensive comments for complex logic
- Implement proper error handling

### File Organization
- Keep related functionality together
- Use consistent naming conventions
- Separate concerns (UI, business logic, data)

### Testing
- Write unit tests for providers and models
- Test UI components with widget tests
- Ensure proper error handling

## Future Enhancements

- [ ] Add more activity types and calorie calculations
- [ ] Implement social features (sharing, challenges)
- [ ] Add workout plans and routines
- [ ] Integrate with fitness trackers and wearables
- [ ] Add nutrition tracking
- [ ] Implement cloud sync
- [ ] Add more detailed analytics and charts
- [ ] AI-based prediction models for personalized recommendations
- [ ] On-device, real-time activity detection and classification

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions, please open an issue on the repository or contact the development team.


---

Looking for a deep dive and demo guide? See the PRESENTATION.md in this repo.

