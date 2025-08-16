# Calories Burnt Estimator - Updates Summary

## Overview
This document summarizes the updates made to the `lib/models` and `lib/providers` folders of the calories_burnt_estimator project, implementing comprehensive BMR, TDEE, and activity calorie calculations.

## 1. User Model Updates (`lib/models/user.dart`)

### New Fields
- All existing fields maintained: `id`, `name`, `age`, `gender`, `height`, `weight`, `activityLevel`, `goal`
- Added comprehensive calculation methods

### New Calculation Methods

#### BMR Calculation (Mifflin-St Jeor Equation)
```dart
double calculateBMR()
```
- **Male Formula**: BMR = (10 × weight in kg) + (6.25 × height in cm) - (5 × age) + 5
- **Female Formula**: BMR = (10 × weight in kg) + (6.25 × height in cm) - (5 × age) - 161
- Returns calories burned at rest per day

#### TDEE Calculation
```dart
double calculateTDEE()
```
- **Formula**: TDEE = BMR × Activity Level Multiplier
- **Activity Multipliers**:
  - Sedentary: 1.2
  - Lightly Active: 1.375
  - Moderately Active: 1.55
  - Very Active: 1.725
  - Extra Active: 1.9

#### Daily Calorie Goal
```dart
double calculateDailyCalorieGoal()
```
- **Weight Loss**: TDEE - 500 calories
- **Weight Maintenance**: TDEE
- **Weight Gain**: TDEE + 500 calories

#### BMI Calculation
```dart
double calculateBMI()
String getBMICategory()
```
- **Formula**: BMI = weight (kg) / height (m)²
- **Categories**: Underweight (< 18.5), Normal (18.5-24.9), Overweight (25-29.9), Obese (≥ 30)

### Enhanced Enums

#### ActivityLevel Enum
- Added `multiplier` getter for TDEE calculations
- Comprehensive display names and descriptions

#### Goal Enum
- Added `calorieAdjustment` getter for daily goal calculations
- Detailed descriptions for each goal

## 2. Activity Model Updates (`lib/models/activity.dart`)

### New Fields
- `metValue`: Metabolic Equivalent of Task (MET) value
- `icon`: Activity icon/emoji
- Maintained existing fields: `id`, `name`, `type`, `date`, `duration`, `caloriesBurnt`

### MET-Based Calorie Calculation
```dart
static double _calculateCaloriesBurned(double metValue, double weightKg, int durationMinutes)
```
- **Formula**: Calories = MET × Weight (kg) × Duration (hours)
- **Examples**:
  - Walking (3.5 mph): 4.3 METs
  - Running (6 mph): 9.8 METs
  - Cycling (moderate): 6.0 METs
  - Swimming (freestyle): 8.3 METs

### New Activity Type Categories
```dart
enum ActivityType {
  cardio,      // Cardiovascular exercises
  strength,    // Strength training
  sports,      // Sports activities
  dailyLife;   // Daily life activities
}
```

### Predefined Activities Class
```dart
class PredefinedActivities
```
- 11 predefined activities with accurate MET values
- Helper methods for activity management
- Activities include: Walking, Running, Cycling, Swimming, Weightlifting, Yoga, Basketball, Soccer, Tennis, House Cleaning, Gardening

## 3. UserProvider Updates (`lib/providers/user_provider.dart`)

### New Methods

#### Calculation Methods
```dart
double getBMR()
double getTDEE()
double getDailyCalorieGoal()
double getBMI()
String getBMICategory()
```

#### Activity Calorie Calculation
```dart
double calculateActivityCalories(Activity activity, int durationMinutes)
double calculateCaloriesForActivity(String activityName, int durationMinutes)
```

#### Activity Creation
```dart
Activity? createActivity({...})
Activity? createActivityFromTemplate({...})
```

#### User Data Access
```dart
double getUserWeight()
double getUserHeight()
int getUserAge()
Gender? getUserGender()
ActivityLevel? getUserActivityLevel()
Goal? getUserGoal()
```

#### Predefined Activities
```dart
List<Activity> getAllPredefinedActivities()
List<Activity> getPredefinedActivitiesByType(ActivityType type)
```

## 4. ActivityProvider Updates (`lib/providers/activity_provider.dart`)

### Enhanced Analysis Methods

#### Activity Analysis
```dart
List<Activity> getActivitiesByType(ActivityType type)
Map<ActivityType, double> getCaloriesByActivityType()
List<MapEntry<String, int>> getMostPerformedActivities()
List<Activity> getHighestCalorieActivities({int limit = 5})
```

#### Statistical Methods
```dart
double getAverageCaloriesPerSession()
int getTotalDuration()
double getAverageDurationPerSession()
```

#### Date Range Methods
```dart
List<Activity> getActivitiesInDateRange(DateTime startDate, DateTime endDate)
List<Activity> getActivitiesForLastDays(int days)
double getCaloriesForLastDays(int days)
```

#### Sorting Methods
```dart
List<Activity> getActivitiesSortedByDate()
List<Activity> getActivitiesSortedByCalories()
List<Activity> getActivitiesSortedByDuration()
```

#### Activity-Specific Methods
```dart
List<Activity> getActivitiesByName(String name)
double getTotalCaloriesForActivity(String activityName)
int getTotalDurationForActivity(String activityName)
```

## 5. JSON Serialization

All models implement comprehensive JSON serialization:

### User Model
```dart
Map<String, dynamic> toJson()
factory User.fromJson(Map<String, dynamic> json)
```

### Activity Model
```dart
Map<String, dynamic> toJson()
factory Activity.fromJson(Map<String, dynamic> json)
```

## 6. Test Implementation

### Main.dart Test Snippet
Added comprehensive test calculations in `main.dart` that print:
- Example user's BMR calculation with formula breakdown
- TDEE calculation with activity multiplier
- Daily calorie goal based on fitness goal
- BMI calculation and category
- Activity calorie burn for 30 minutes of various activities
- Predefined activities demonstration

### Standalone Test File
Created `test_calculations.dart` for independent testing:
- Demonstrates all calculation methods
- Shows different user scenarios (male/female)
- Displays formula breakdowns and results

## 7. Inline Comments

All calculation methods include detailed inline comments explaining:
- Formula sources and scientific basis
- Step-by-step calculation breakdowns
- Parameter explanations
- Return value descriptions
- Usage examples

## 8. Key Features Implemented

✅ **BMR Calculation**: Mifflin-St Jeor Equation for accurate basal metabolic rate
✅ **TDEE Calculation**: Activity level multipliers for total daily energy expenditure
✅ **MET-Based Activity Calories**: Scientific calorie burn calculation using MET values
✅ **BMI Calculation**: Body mass index with category classification
✅ **Goal-Based Calorie Targets**: Weight loss, maintenance, and gain calculations
✅ **Predefined Activities**: 11 activities with accurate MET values
✅ **JSON Serialization**: Complete database storage support
✅ **Comprehensive Testing**: Demo calculations with formula breakdowns
✅ **Detailed Documentation**: Inline comments explaining all formulas

## Usage Example

```dart
// Create a user
final user = User.create(
  name: 'John Doe',
  age: 30,
  gender: Gender.male,
  weight: 75.0,
  height: 175.0,
  activityLevel: ActivityLevel.moderatelyActive,
  goal: Goal.maintainWeight,
);

// Calculate BMR and TDEE
final bmr = user.calculateBMR(); // ~1,700 calories
final tdee = user.calculateTDEE(); // ~2,635 calories

// Calculate activity calories
final walkingCalories = Activity._calculateCaloriesBurned(4.3, user.weight, 30); // ~161 calories
```

## Next Steps

The models and providers are now ready for:
1. Database integration using SQLite
2. UI implementation for user profile setup
3. Activity logging screens
4. Progress tracking and analytics
5. Notification scheduling based on user goals


