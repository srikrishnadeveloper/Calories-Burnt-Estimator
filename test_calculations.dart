// Test file to demonstrate BMR and activity calorie calculations
// Run with: dart test_calculations.dart

import 'lib/models/user.dart';
import 'lib/models/activity.dart';

void main() {
  print('=== CALORIES BURNT ESTIMATOR - TEST CALCULATIONS ===\n');

  // Create a test user (30-year-old male, 75kg, 175cm, moderately active, goal: maintain weight)
  final testUser = User.create(
    name: 'Test User',
    age: 30,
    gender: Gender.male,
    weight: 75.0, // 75 kg
    height: 175.0, // 175 cm
    activityLevel: ActivityLevel.moderatelyActive,
    goal: Goal.maintainWeight,
  );

  // Calculate and display BMR
  final bmr = testUser.calculateBMR();
  print('📊 USER BMR CALCULATION:');
  print(
      '   User: ${testUser.name} (${testUser.age} years, ${testUser.gender.displayName})');
  print('   Weight: ${testUser.weight} kg, Height: ${testUser.height} cm');
  print('   BMR: ${bmr.toStringAsFixed(1)} calories/day');
  print(
      '   Formula: (10 × ${testUser.weight}) + (6.25 × ${testUser.height}) - (5 × ${testUser.age}) + 5');
  print(
      '   Calculation: ${(10 * testUser.weight)} + ${(6.25 * testUser.height)} - ${(5 * testUser.age)} + 5 = ${bmr.toStringAsFixed(1)}');

  // Calculate and display TDEE
  final tdee = testUser.calculateTDEE();
  print('\n📈 USER TDEE CALCULATION:');
  print('   Activity Level: ${testUser.activityLevel.displayName}');
  print('   Activity Multiplier: ${testUser.activityLevel.multiplier}');
  print('   TDEE: ${tdee.toStringAsFixed(1)} calories/day');
  print('   Formula: BMR × Activity Multiplier');
  print(
      '   Calculation: ${bmr.toStringAsFixed(1)} × ${testUser.activityLevel.multiplier} = ${tdee.toStringAsFixed(1)}');

  // Calculate and display daily calorie goal
  final dailyGoal = testUser.calculateDailyCalorieGoal();
  print('\n🎯 DAILY CALORIE GOAL:');
  print('   Goal: ${testUser.goal.displayName}');
  print('   Daily Calorie Goal: ${dailyGoal.toStringAsFixed(1)} calories/day');
  print('   Adjustment: ${testUser.goal.calorieAdjustment} calories');

  // Calculate and display BMI
  final bmi = testUser.calculateBMI();
  final bmiCategory = testUser.getBMICategory();
  print('\n⚖️ BMI CALCULATION:');
  print('   BMI: ${bmi.toStringAsFixed(1)}');
  print('   Category: $bmiCategory');
  print('   Formula: Weight (kg) / Height (m)²');
  print(
      '   Calculation: ${testUser.weight} / (${testUser.height / 100})² = ${bmi.toStringAsFixed(1)}');

  // Test activity calorie calculations
  print('\n🏃‍♂️ ACTIVITY CALORIE CALCULATIONS:');

  // Test walking for 30 minutes
  final walkingCalories =
      Activity.calculateCaloriesBurned(4.3, testUser.weight, 30);
  print('   Walking (30 min):');
  print('     MET Value: 4.3');
  print('     Duration: 30 minutes');
  print('     Calories: ${walkingCalories.toStringAsFixed(1)}');
  print('     Formula: MET × Weight × Duration (hours)');
  print(
      '     Calculation: 4.3 × ${testUser.weight} × (30/60) = ${walkingCalories.toStringAsFixed(1)}');

  // Test running for 30 minutes
  final runningCalories =
      Activity.calculateCaloriesBurned(9.8, testUser.weight, 30);
  print('\n   Running (30 min):');
  print('     MET Value: 9.8');
  print('     Duration: 30 minutes');
  print('     Calories: ${runningCalories.toStringAsFixed(1)}');
  print('     Formula: MET × Weight × Duration (hours)');
  print(
      '     Calculation: 9.8 × ${testUser.weight} × (30/60) = ${runningCalories.toStringAsFixed(1)}');

  // Test cycling for 30 minutes
  final cyclingCalories =
      Activity.calculateCaloriesBurned(6.0, testUser.weight, 30);
  print('\n   Cycling (30 min):');
  print('     MET Value: 6.0');
  print('     Duration: 30 minutes');
  print('     Calories: ${cyclingCalories.toStringAsFixed(1)}');
  print('     Formula: MET × Weight × Duration (hours)');
  print(
      '     Calculation: 6.0 × ${testUser.weight} × (30/60) = ${cyclingCalories.toStringAsFixed(1)}');

  // Test predefined activities
  print('\n📋 PREDEFINED ACTIVITIES:');
  final predefinedActivities = PredefinedActivities.getAllActivities();
  for (final activity in predefinedActivities.take(5)) {
    // Show first 5
    final calories = Activity.calculateCaloriesBurned(
        activity.metValue, testUser.weight, 30);
    print(
        '   ${activity.icon} ${activity.name} (30 min): ${calories.toStringAsFixed(1)} calories (MET: ${activity.metValue})');
  }

  // Test different user scenarios
  print('\n👥 DIFFERENT USER SCENARIOS:');

  // Female user scenario
  final femaleUser = User.create(
    name: 'Female User',
    age: 25,
    gender: Gender.female,
    weight: 60.0,
    height: 165.0,
    activityLevel: ActivityLevel.lightlyActive,
    goal: Goal.loseWeight,
  );

  final femaleBmr = femaleUser.calculateBMR();
  final femaleTdee = femaleUser.calculateTDEE();
  final femaleGoal = femaleUser.calculateDailyCalorieGoal();

  print('   Female User (25 years, 60kg, 165cm, lightly active, lose weight):');
  print('     BMR: ${femaleBmr.toStringAsFixed(1)} calories/day');
  print('     TDEE: ${femaleTdee.toStringAsFixed(1)} calories/day');
  print('     Daily Goal: ${femaleGoal.toStringAsFixed(1)} calories/day');

  // Test activity for female user
  final femaleWalkingCalories =
      Activity.calculateCaloriesBurned(4.3, femaleUser.weight, 30);
  print(
      '     Walking (30 min): ${femaleWalkingCalories.toStringAsFixed(1)} calories');

  print('\n=== END TEST CALCULATIONS ===');
}
