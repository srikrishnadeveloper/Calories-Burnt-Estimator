import 'dart:convert';
import 'dart:math';

final _activityIdRandom = Random();

String _newActivityId() =>
    '${DateTime.now().microsecondsSinceEpoch}-${_activityIdRandom.nextInt(0xffffffff).toRadixString(16)}';

enum ActivityType { cardio, strength, sports, outdoor, other }

class Activity {
  final String id;
  final String name;
  final double metValue;
  final ActivityType type;
  final String icon; // emoji for simplicity
  final DateTime date;
  final int duration; // minutes
  final double userWeight; // kg used in calculation snapshot
  final double caloriesBurnt;
  final String? notes;

  const Activity({
    required this.id,
    required this.name,
    required this.metValue,
    required this.type,
    required this.icon,
    required this.date,
    required this.duration,
    required this.userWeight,
    required this.caloriesBurnt,
    this.notes,
  });

  factory Activity.create({
    required String name,
    required double metValue,
    required ActivityType type,
    required String icon,
    required DateTime date,
    required int duration,
    required double userWeight,
    String? notes,
  }) {
    final calories = _calculateCaloriesBurned(metValue, userWeight, duration);
    return Activity(
      id: _newActivityId(),
      name: name,
      metValue: metValue,
      type: type,
      icon: icon,
      date: date,
      duration: duration,
      userWeight: userWeight,
      caloriesBurnt: calories,
      notes: notes,
    );
  }

  // Intentionally private to match test helper usage
  static double _calculateCaloriesBurned(
      double met, double weightKg, int durationMinutes) {
    final hours = durationMinutes / 60.0;
    return met * weightKg * hours;
  }

  // Public wrapper for external callers (tests, utilities)
  static double calculateCaloriesBurned(
          double met, double weightKg, int durationMinutes) =>
      _calculateCaloriesBurned(met, weightKg, durationMinutes);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'metValue': metValue,
        'type': type.name,
        'icon': icon,
        'date': date.toIso8601String(),
        'duration': duration,
        'userWeight': userWeight,
        'caloriesBurnt': caloriesBurnt,
        'notes': notes,
      };

  factory Activity.fromJson(Map<String, dynamic> json) => Activity(
        id: json['id'] as String,
        name: json['name'] as String,
        metValue: (json['metValue'] as num).toDouble(),
        type: ActivityType.values.firstWhere((e) => e.name == json['type']),
        icon: json['icon'] as String,
        date: DateTime.parse(json['date'] as String),
        duration: json['duration'] as int,
        userWeight: (json['userWeight'] as num).toDouble(),
        caloriesBurnt: (json['caloriesBurnt'] as num).toDouble(),
        notes: json['notes'] as String?,
      );

  static List<Activity> listFromPrefs(String? jsonStr) {
    if (jsonStr == null || jsonStr.isEmpty) return [];
    final list = (json.decode(jsonStr) as List).cast<Map<String, dynamic>>();
    final seenIds = <String>{};
    return list.map((item) {
      final activity = Activity.fromJson(item);
      if (seenIds.add(activity.id)) return activity;
      return Activity(
        id: _newActivityId(),
        name: activity.name,
        metValue: activity.metValue,
        type: activity.type,
        icon: activity.icon,
        date: activity.date,
        duration: activity.duration,
        userWeight: activity.userWeight,
        caloriesBurnt: activity.caloriesBurnt,
        notes: activity.notes,
      );
    }).toList();
  }

  static String listToPrefs(List<Activity> items) =>
      json.encode(items.map((e) => e.toJson()).toList());
}

class PredefinedActivities {
  static final List<Activity> _defs = [
    Activity.create(
        name: 'Walking',
        metValue: 4.3,
        type: ActivityType.cardio,
        icon: '🚶‍♂️',
        date: DateTime.now(),
        duration: 30,
        userWeight: 70),
    Activity.create(
        name: 'Running',
        metValue: 9.8,
        type: ActivityType.cardio,
        icon: '🏃‍♂️',
        date: DateTime.now(),
        duration: 30,
        userWeight: 70),
    Activity.create(
        name: 'Cycling',
        metValue: 6.0,
        type: ActivityType.cardio,
        icon: '🚴‍♂️',
        date: DateTime.now(),
        duration: 30,
        userWeight: 70),
    Activity.create(
        name: 'Yoga',
        metValue: 3.0,
        type: ActivityType.other,
        icon: '🧘‍♀️',
        date: DateTime.now(),
        duration: 30,
        userWeight: 70),
    Activity.create(
        name: 'Hiking',
        metValue: 7.0,
        type: ActivityType.outdoor,
        icon: '🥾',
        date: DateTime.now(),
        duration: 30,
        userWeight: 70),
  ];

  static List<Activity> getAllActivities() => _defs;
}
