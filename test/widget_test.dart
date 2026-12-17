import 'package:flutter_test/flutter_test.dart';

import 'package:calories_burnt_estimator/main.dart';
import 'package:calories_burnt_estimator/models/activity.dart';
import 'package:calories_burnt_estimator/providers/activity_provider.dart';
import 'package:calories_burnt_estimator/services/local_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
}
