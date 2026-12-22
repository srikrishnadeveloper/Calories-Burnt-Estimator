import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:calories_burnt_estimator/main.dart';
import 'package:calories_burnt_estimator/models/activity.dart';
import 'package:calories_burnt_estimator/models/user.dart';
import 'package:calories_burnt_estimator/providers/activity_provider.dart';
import 'package:calories_burnt_estimator/services/local_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:calories_burnt_estimator/utils/health_validation.dart';

void main() {
  testWidgets('profile setup renders for a new user',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Create Your Profile'), findsOneWidget);
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Age'), findsOneWidget);
    expect(find.text('Weight (kg)'), findsOneWidget);
    expect(find.text('Height (cm)'), findsOneWidget);
    expect(find.textContaining('Private health tracking'), findsOneWidget);
    expect(find.text('offline profile'), findsOneWidget);
    expect(find.text('MET estimates'), findsOneWidget);
    expect(find.text('GPS path'), findsOneWidget);
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
  });

  test(
      'health input validation accepts broad adult boundaries and rejects impossible values',
      () {
    expect(HealthInputValidation.age('19'), isNull);
    expect(HealthInputValidation.age('120'), isNull);
    expect(HealthInputValidation.weightKg('20'), isNull);
    expect(HealthInputValidation.weightKg('500'), isNull);
    expect(HealthInputValidation.heightCm('100'), isNull);
    expect(HealthInputValidation.heightCm('250'), isNull);

    expect(HealthInputValidation.age('18'), isNotNull);
    expect(HealthInputValidation.age('121'), isNotNull);
    expect(HealthInputValidation.age('30.5'), isNotNull);
    expect(HealthInputValidation.weightKg('19.9'), isNotNull);
    expect(HealthInputValidation.weightKg('500.1'), isNotNull);
    expect(HealthInputValidation.weightKg('NaN'), isNotNull);
    expect(HealthInputValidation.heightCm('99.9'), isNotNull);
    expect(HealthInputValidation.heightCm('250.1'), isNotNull);

    expect(HealthInputValidation.manualDurationMinutes('1'), 1);
    expect(HealthInputValidation.manualDurationMinutes('1440'), 1440);
    expect(HealthInputValidation.manualDurationMinutes('0'), isNull);
    expect(HealthInputValidation.manualDurationMinutes('-5'), isNull);
    expect(HealthInputValidation.manualDurationMinutes('30.5'), isNull);
    expect(HealthInputValidation.manualDurationMinutes('1441'), isNull);
  });

  testWidgets('impossible profile measurements do not save',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byType(TextFormField).at(0), 'Boundary Test');
    await tester.enterText(find.byType(TextFormField).at(1), '500');
    await tester.enterText(find.byType(TextFormField).at(2), '1000');
    await tester.enterText(find.byType(TextFormField).at(3), '20');
    await tester.ensureVisible(find.text('Save Profile'));
    await tester.tap(find.text('Save Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Use 19–120 years'), findsOneWidget);
    expect(find.text('Use 20–500 kg'), findsOneWidget);
    expect(find.text('Use 100–250 cm'), findsOneWidget);
    expect(find.text('Create Your Profile'), findsOneWidget);
  });

  test('activity IDs stay unique even when entries are created together', () {
    final first = Activity.create(
      name: 'Walking',
      metValue: 4.3,
      type: ActivityType.cardio,
      icon: '🚶‍♂️',
      date: DateTime.now(),
      duration: 20,
      userWeight: 70,
    );
    final second = Activity.create(
      name: 'Running',
      metValue: 9.8,
      type: ActivityType.cardio,
      icon: '🏃‍♂️',
      date: DateTime.now(),
      duration: 20,
      userWeight: 70,
    );

    expect(first.id, isNot(second.id));

    final migrated = Activity.listFromPrefs(
      Activity.listToPrefs([
        Activity(
          id: 'duplicate',
          name: 'Walking',
          metValue: 4.3,
          type: ActivityType.cardio,
          icon: '🚶‍♂️',
          date: DateTime.now(),
          duration: 20,
          userWeight: 70,
          caloriesBurnt: 100,
        ),
        Activity(
          id: 'duplicate',
          name: 'Running',
          metValue: 9.8,
          type: ActivityType.cardio,
          icon: '🏃‍♂️',
          date: DateTime.now(),
          duration: 20,
          userWeight: 70,
          caloriesBurnt: 200,
        ),
      ]),
    );
    expect(migrated.map((activity) => activity.id).toSet().length, 2);
  });

  test('manual MET activities persist and roll into daily and weekly totals',
      () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final provider = ActivityProvider();
    final activity = Activity.create(
      name: 'Cycling',
      metValue: 6.0,
      type: ActivityType.cardio,
      icon: '🚴‍♂️',
      date: DateTime.now(),
      duration: 30,
      userWeight: 70,
      notes: 'Manual MET entry',
    );

    await provider.add(activity);

    final stored = await LocalStorageService().loadActivities();
    expect(stored.single.name, 'Cycling');
    expect(stored.single.notes, 'Manual MET entry');
    expect(provider.totalCaloriesToday, closeTo(210, 0.01));
    expect(provider.totalCaloriesWeek, closeTo(210, 0.01));
  });

  test('clearAllData removes health, goal and path keys only', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({
      'user_profile': '{"name":"Erase Test"}',
      'activities': '[]',
      'daily_steps_goal': 12000,
      'path_20261219': '[]',
      'unrelated_preference': 'keep',
    });

    await LocalStorageService().clearAllData(suppressDemoSeed: true);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('user_profile'), isFalse);
    expect(prefs.containsKey('activities'), isFalse);
    expect(prefs.containsKey('daily_steps_goal'), isFalse);
    expect(prefs.containsKey('path_20261219'), isFalse);
    expect(prefs.getString('unrelated_preference'), 'keep');
    expect(prefs.getBool('demo_seed_suppressed'), isTrue);
  });

  test('activity provider erasure resets in-memory evidence', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final provider = ActivityProvider();
    await provider.add(Activity.create(
      name: 'Cycling',
      metValue: 6.0,
      type: ActivityType.cardio,
      icon: '🚴‍♂️',
      date: DateTime.now(),
      duration: 30,
      userWeight: 70,
    ));
    await provider.setDailyGoal(12000);

    await provider.eraseAllData();

    expect(provider.activities, isEmpty);
    expect(provider.dailyGoal, 10000);
    expect(provider.path, isEmpty);
    expect(provider.currentPosition, isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('activities'), isFalse);
    expect(prefs.containsKey('daily_steps_goal'), isFalse);
  });

  testWidgets('settings can cancel or confirm local data erasure',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final user = User.create(
      name: 'Erase Test',
      age: 30,
      gender: Gender.male,
      weight: 70,
      height: 175,
      activityLevel: ActivityLevel.moderatelyActive,
      goal: Goal.maintainWeight,
    );
    SharedPreferences.setMockInitialValues({
      'user_profile': json.encode(user.toJson()),
      'activities': '[]',
      'daily_steps_goal': 12000,
      'path_20261219': '[]',
    });
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Erase local data'), findsOneWidget);

    await tester.tap(find.text('Erase local data'));
    await tester.pumpAndSettle();
    expect(find.text('Erase local data?'), findsOneWidget);
    await tester.tap(find.text('Keep data'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Erase local data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Erase data'));
    await tester.pumpAndSettle();

    expect(find.text('Create Your Profile'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('user_profile'), isFalse);
    expect(prefs.containsKey('activities'), isFalse);
    expect(prefs.containsKey('daily_steps_goal'), isFalse);
    expect(prefs.containsKey('path_20261219'), isFalse);
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
  });
}
