import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';
import '../models/activity.dart';
import '../models/path_point.dart';

class LocalStorageService {
  static const _userKey = 'user_profile';
  static const _activitiesKey = 'activities';
  static const _dailyGoalKey = 'daily_steps_goal';
  static const _pathPrefix = 'path_'; // key prefix, then yyyymmdd
  static const _demoSeedSuppressedKey = 'demo_seed_suppressed';

  Future<Map<String, dynamic>> getStorageStats() async {
    final prefs = await SharedPreferences.getInstance();
    final hasUser = prefs.containsKey(_userKey);
    final activities = Activity.listFromPrefs(prefs.getString(_activitiesKey));
    return {
      'hasUserProfile': hasUser,
      'activityCount': activities.length,
      'totalKeys': prefs.getKeys().length,
    };
  }

  Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, json.encode(user.toJson()));
  }

  Future<User?> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_userKey);
    if (data == null) return null;
    return User.fromJson(json.decode(data) as Map<String, dynamic>);
  }

  Future<void> saveActivity(Activity activity) async {
    final prefs = await SharedPreferences.getInstance();
    final list = Activity.listFromPrefs(prefs.getString(_activitiesKey));
    list.add(activity);
    await prefs.setString(_activitiesKey, Activity.listToPrefs(list));
  }

  Future<List<Activity>> loadActivities() async {
    final prefs = await SharedPreferences.getInstance();
    return Activity.listFromPrefs(prefs.getString(_activitiesKey));
  }

  Future<void> deleteActivity(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final list = Activity.listFromPrefs(prefs.getString(_activitiesKey));
    list.removeWhere((a) => a.id == id);
    await prefs.setString(_activitiesKey, Activity.listToPrefs(list));
  }

  Future<int> getActivityCount() async => (await loadActivities()).length;

  Future<bool> hasUserProfile() async => (await loadUser()) != null;

  Future<int> getDailyStepsGoal() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_dailyGoalKey) ?? 10000; // default 10k
  }

  Future<void> setDailyStepsGoal(int steps) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_dailyGoalKey, steps);
  }

  Future<void> clearAllData({bool suppressDemoSeed = false}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_activitiesKey);
    await prefs.remove(_dailyGoalKey);
    final toRemove = prefs.getKeys().where((k) => k.startsWith(_pathPrefix));
    for (final k in toRemove) {
      await prefs.remove(k);
    }
    if (suppressDemoSeed) {
      await prefs.setBool(_demoSeedSuppressedKey, true);
    }
  }

  Future<bool> isDemoSeedSuppressed() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_demoSeedSuppressedKey) ?? false;
  }

  Future<void> insertDummyData() async {
    final demoUser = User.create(
      name: 'Alex',
      age: 28,
      gender: Gender.male,
      weight: 72,
      height: 178,
      activityLevel: ActivityLevel.moderatelyActive,
      goal: Goal.maintainWeight,
    );
    await saveUser(demoUser);

    final now = DateTime.now();
    final items = [
      Activity.create(
        name: 'Morning Run',
        metValue: 9.8,
        type: ActivityType.cardio,
        icon: '🏃‍♂️',
        date: now.subtract(const Duration(days: 1)),
        duration: 30,
        userWeight: demoUser.weight,
      ),
      Activity.create(
        name: 'Cycling',
        metValue: 6.0,
        type: ActivityType.cardio,
        icon: '🚴‍♂️',
        date: now.subtract(const Duration(days: 2)),
        duration: 45,
        userWeight: demoUser.weight,
      ),
    ];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activitiesKey, Activity.listToPrefs(items));
  }

  // --- Path persistence ---
  String _dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$_pathPrefix$y$m$d';
  }

  Future<void> appendPathPoints(List<PathPoint> points) async {
    if (points.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final key = _dateKey(points.first.timestamp);
    final existingStr = prefs.getString(key);
    final List<Map<String, dynamic>> arr = existingStr == null
        ? []
        : (json.decode(existingStr) as List).cast<Map<String, dynamic>>();
    arr.addAll(points.map((e) => e.toJson()));
    await prefs.setString(key, json.encode(arr));
  }

  Future<List<PathPoint>> loadPathForDate(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _dateKey(date);
    final str = prefs.getString(key);
    if (str == null) return [];
    final list = (json.decode(str) as List).cast<Map<String, dynamic>>();
    return list.map(PathPoint.fromJson).toList();
  }

  Future<List<DateTime>> listPathDates() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith(_pathPrefix));
    final dates = <DateTime>[];
    for (final k in keys) {
      final part = k.substring(_pathPrefix.length);
      if (part.length == 8) {
        final y = int.tryParse(part.substring(0, 4));
        final m = int.tryParse(part.substring(4, 6));
        final d = int.tryParse(part.substring(6, 8));
        if (y != null && m != null && d != null) {
          dates.add(DateTime(y, m, d));
        }
      }
    }
    dates.sort((a, b) => b.compareTo(a));
    return dates;
  }

  Future<void> clearPathForDate(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _dateKey(date);
    await prefs.remove(key);
  }
}
