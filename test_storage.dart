// Test file to demonstrate LocalStorageService functionality
// Run with: dart test_storage.dart

import 'lib/services/local_storage_service.dart';
import 'lib/models/user.dart';
import 'lib/models/activity.dart';

void main() async {
  print('=== LOCAL STORAGE SERVICE TEST ===\n');
  
  final storageService = LocalStorageService();
  
  try {
    // Test 1: Check initial storage state
    print('📊 TEST 1: Initial Storage State');
    final initialStats = await storageService.getStorageStats();
    print('   - Has User Profile: ${initialStats['hasUserProfile']}');
    print('   - Activity Count: ${initialStats['activityCount']}');
    print('   - Total Keys: ${initialStats['totalKeys']}');
    
    // Test 2: Create and save a user
    print('\n👤 TEST 2: User Profile Operations');
    final testUser = User.create(
      name: 'Test User',
      age: 30,
      gender: Gender.male,
      weight: 75.0,
      height: 175.0,
      activityLevel: ActivityLevel.moderatelyActive,
      goal: Goal.maintainWeight,
    );
    
    await storageService.saveUser(testUser);
    print('   ✅ User saved: ${testUser.name}');
    
    // Test 3: Load user from storage
    final loadedUser = await storageService.loadUser();
    if (loadedUser != null) {
      print('   ✅ User loaded: ${loadedUser.name}');
      print('   - BMR: ${loadedUser.calculateBMR().toStringAsFixed(1)} calories/day');
      print('   - TDEE: ${loadedUser.calculateTDEE().toStringAsFixed(1)} calories/day');
    } else {
      print('   ❌ Failed to load user');
    }
    
    // Test 4: Create and save activities
    print('\n🏃‍♂️ TEST 3: Activity Operations');
    final now = DateTime.now();
    final testActivities = [
      Activity.create(
        name: 'Morning Run',
        metValue: 9.8,
        type: ActivityType.cardio,
        icon: '🏃‍♂️',
        date: now.subtract(const Duration(days: 1)),
        duration: 45,
        userWeight: testUser.weight,
        notes: 'Great morning run in the park',
      ),
      Activity.create(
        name: 'Weightlifting',
        metValue: 5.0,
        type: ActivityType.strength,
        icon: '💪',
        date: now.subtract(const Duration(days: 2)),
        duration: 60,
        userWeight: testUser.weight,
        notes: 'Upper body workout',
      ),
      Activity.create(
        name: 'Walking',
        metValue: 4.3,
        type: ActivityType.cardio,
        icon: '🚶‍♂️',
        date: now.subtract(const Duration(days: 3)),
        duration: 30,
        userWeight: testUser.weight,
        notes: 'Evening walk',
      ),
    ];
    
    for (final activity in testActivities) {
      await storageService.saveActivity(activity);
      print('   ✅ Activity saved: ${activity.name} (${activity.caloriesBurnt.toStringAsFixed(1)} cal)');
    }
    
    // Test 5: Load activities from storage
    final loadedActivities = await storageService.loadActivities();
    print('\n   📋 Loaded Activities:');
    for (final activity in loadedActivities) {
      print('   - ${activity.icon} ${activity.name}: ${activity.caloriesBurnt.toStringAsFixed(1)} cal (${activity.duration} min)');
    }
    
    // Test 6: Check updated storage stats
    print('\n📊 TEST 4: Updated Storage Statistics');
    final updatedStats = await storageService.getStorageStats();
    print('   - Has User Profile: ${updatedStats['hasUserProfile']}');
    print('   - Activity Count: ${updatedStats['activityCount']}');
    print('   - Total Keys: ${updatedStats['totalKeys']}');
    
    // Test 7: Delete an activity
    if (loadedActivities.isNotEmpty) {
      print('\n🗑️ TEST 5: Delete Activity');
      final activityToDelete = loadedActivities.first;
      await storageService.deleteActivity(activityToDelete.id);
      print('   ✅ Activity deleted: ${activityToDelete.name}');
      
      final remainingActivities = await storageService.loadActivities();
      print('   📋 Remaining activities: ${remainingActivities.length}');
    }
    
    // Test 8: Test activity count
    print('\n📈 TEST 6: Activity Count');
    final activityCount = await storageService.getActivityCount();
    print('   - Total activities in storage: $activityCount');
    
    // Test 9: Check user profile existence
    print('\n👤 TEST 7: User Profile Check');
    final hasUser = await storageService.hasUserProfile();
    print('   - User profile exists: $hasUser');
    
    // Test 10: Clear all data
    print('\n🧹 TEST 8: Clear All Data');
    await storageService.clearAllData();
    print('   ✅ All data cleared');
    
    final finalStats = await storageService.getStorageStats();
    print('   📊 Final stats:');
    print('   - Has User Profile: ${finalStats['hasUserProfile']}');
    print('   - Activity Count: ${finalStats['activityCount']}');
    print('   - Total Keys: ${finalStats['totalKeys']}');
    
    // Test 11: Insert dummy data
    print('\n🎭 TEST 9: Insert Dummy Data');
    await storageService.insertDummyData();
    print('   ✅ Dummy data inserted');
    
    final dummyStats = await storageService.getStorageStats();
    print('   📊 Dummy data stats:');
    print('   - Has User Profile: ${dummyStats['hasUserProfile']}');
    print('   - Activity Count: ${dummyStats['activityCount']}');
    
    // Load and display dummy data
    final dummyUser = await storageService.loadUser();
    final dummyActivities = await storageService.loadActivities();
    
    if (dummyUser != null) {
      print('   👤 Dummy User: ${dummyUser.name}');
      print('   - BMR: ${dummyUser.calculateBMR().toStringAsFixed(1)} calories/day');
      print('   - TDEE: ${dummyUser.calculateTDEE().toStringAsFixed(1)} calories/day');
    }
    
    print('   📋 Dummy Activities:');
    for (final activity in dummyActivities) {
      print('   - ${activity.icon} ${activity.name}: ${activity.caloriesBurnt.toStringAsFixed(1)} cal');
    }
    
    print('\n✅ All storage tests completed successfully!');
    
  } catch (e) {
    print('❌ Error during storage testing: $e');
  }
  
  print('\n=== END STORAGE TEST ===');
}

