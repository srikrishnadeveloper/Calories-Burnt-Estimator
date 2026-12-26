# Calories Burnt Estimator - Folder Structure

A comprehensive guide to the project's folder and file organization with descriptions for easy navigation and understanding.

## Root Directory

```
cal/
├── .git/                           # Git version control directory
│                                   # Contains commit history, branches, and repository metadata
├── .gitignore                      # Git ignore file specifying files/folders to exclude from version control
│                                   # Prevents tracking of build artifacts, IDE files, and temporary files
├── .metadata                       # Flutter project metadata file
│                                   # Contains project configuration and Flutter SDK version information
├── analysis_options.yaml           # Dart/Flutter static analysis configuration
│                                   # Defines linting rules and code quality standards for the project
├── android/                        # Android platform-specific code and configuration
│                                   # Contains native Android build files and platform integration code
├── devtools_options.yaml           # Flutter DevTools configuration file
│                                   # Specifies debugging and development tool preferences
├── lib/                            # Main Dart source code directory
│                                   # Contains all Flutter application logic, UI, and business code
├── pubspec.lock                    # Dependency lock file with exact package versions
│                                   # Ensures consistent package versions across different environments
├── pubspec.yaml                    # Flutter project configuration and dependencies
│                                   # Defines app metadata, dependencies, assets, and build settings
├── test/                           # Unit and widget test directory
│                                   # Contains automated tests for validating app functionality
├── test_calculations.dart          # Standalone test file for calorie calculation validation
│                                   # Demonstrates BMR, TDEE, and activity calorie calculations
├── test_storage.dart              # Local storage service test and demonstration file
│                                   # Tests offline data persistence functionality
├── FOLDER_STRUCTURE.md             # This file - comprehensive folder and file structure documentation
│                                   # Provides detailed descriptions of project organization and architecture
├── PRESENTATION.md                 # Comprehensive project presentation and technical documentation
│                                   # Contains detailed architecture, API, and implementation guides
├── README.md                       # Project overview, setup instructions, and basic documentation
│                                   # Main entry point for understanding the project
├── STORAGE_SERVICE_SUMMARY.md      # Documentation for local storage implementation
│                                   # Details offline data persistence features and usage
└── UPDATES_SUMMARY.md              # Summary of recent updates to models and providers
                                    # Tracks changes to data models and state management
```

## Planned Assets Structure (Referenced in pubspec.yaml)

```
assets/                             # Application assets directory (to be created)
├── images/                         # Image assets for app UI and icons
│                                   # Will contain app icons, illustrations, and graphics
├── data/                           # Static data files for app functionality
│                                   # May include activity templates, MET values, and configuration
└── fonts/                          # Custom font files (currently commented out)
                                    # Planned Poppins font family for consistent typography
```

## lib/ Directory Structure

```
lib/
├── main.dart                       # Application entry point and initialization
│                                   # Sets up providers, themes, and app configuration
├── models/                         # Data model classes directory
│   ├── activity.dart               # Activity and ActivityType data models
│   │                               # Defines workout activities with calorie calculations and MET values
│   ├── path_point.dart             # GPS location data model for activity tracking
│   │                               # Represents geographic coordinates with timestamps for route tracking
│   └── user.dart                   # User profile data model with BMR/TDEE calculations
│                                   # Contains user demographics, fitness goals, and metabolic calculations
├── providers/                      # State management using Provider pattern
│   ├── activity_provider.dart      # Manages workout activities and fitness tracking state
│   │                               # Handles activity CRUD operations, statistics, and live tracking
│   └── user_provider.dart          # Manages user profile data and preferences
│                                   # Handles user authentication, profile updates, and data persistence
├── screens/                        # UI screen widgets and navigation
│   ├── home_screen.dart            # Main dashboard with activity tracking and statistics
│   │                               # Displays live metrics, activity history, and navigation controls
│   └── profile_setup_screen.dart   # User profile creation and editing interface
│                                   # Collects user demographics and fitness goals for personalized calculations
├── services/                       # Business logic and external service integrations
│   ├── activity_recorder_service.dart # Real-time activity tracking with sensors
│   │                               # Integrates pedometer, GPS, and IMU sensors for live fitness data
│   └── local_storage_service.dart  # Offline data persistence using SharedPreferences
│                                   # Handles local storage of user profiles and activity history
└── utils/                          # Utility classes and helper functions
    ├── app_colors.dart             # Application color palette and theme colors
    │                               # Defines consistent color scheme for UI components
    └── app_theme.dart              # Material Design theme configuration
                                    # Sets up dark/light themes with custom styling
```

## Android Directory Structure

```
android/
├── .gitignore                      # Android-specific git ignore rules
│                                   # Excludes Android build artifacts and temporary files
├── app/                            # Android application module
│                                   # Contains Android app configuration and native code
├── build.gradle                    # Project-level Gradle build configuration
│                                   # Defines Android build tools and project dependencies
├── build.gradle.kts                # Kotlin DSL version of build configuration
│                                   # Alternative build script format with type safety
├── gradle/                         # Gradle wrapper and configuration directory
│                                   # Contains Gradle distribution and build tool settings
├── gradle.properties              # Gradle build properties and JVM settings
│                                   # Configures build performance and Android SDK options
├── settings.gradle                 # Gradle project settings and module configuration
│                                   # Defines project structure and included modules
└── settings.gradle.kts             # Kotlin DSL version of settings configuration
                                    # Type-safe project configuration with IDE support
```

## Test Directory Structure

```
test/
└── widget_test.dart                # Flutter widget and integration tests
                                    # Contains automated tests for UI components and app functionality
```

## Key Documentation Files

### Core Documentation
- **README.md**: Primary project documentation with setup instructions and feature overview
- **PRESENTATION.md**: Comprehensive technical documentation with architecture details and API references

### Technical Summaries  
- **STORAGE_SERVICE_SUMMARY.md**: Documentation for offline data persistence implementation
- **UPDATES_SUMMARY.md**: Change log for recent model and provider updates

### Test Files
- **test_calculations.dart**: Standalone calculator validation with BMR/TDEE formulas
- **test_storage.dart**: Local storage service testing and demonstration

## Project Architecture

This Flutter application follows a clean architecture pattern with clear separation of concerns:

- **Models**: Data structures and business entities
- **Providers**: State management using the Provider pattern  
- **Services**: External integrations and business logic
- **Screens**: User interface and navigation
- **Utils**: Shared utilities and configuration

The app supports offline-first functionality with local data persistence and real-time fitness tracking using device sensors.