import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:geolocator/geolocator.dart' hide ActivityType;

import '../models/activity.dart';
import '../models/path_point.dart';
import '../models/user.dart';
import '../services/local_storage_service.dart';
import '../services/activity_recorder_service.dart';
import 'user_provider.dart';

const _demoMode = String.fromEnvironment('CALORIES_DEMO') == 'true';

class ActivityProvider extends ChangeNotifier {
  final _storage = LocalStorageService();
  final List<Activity> _activities = [];
  final _recorder = ActivityRecorderService();
  StreamSubscription<int>? _stepsSub;
  StreamSubscription<double>? _kcalSub;
  StreamSubscription<double>? _paceSub;
  StreamSubscription<Position>? _curPosSub;
  int _liveSteps = 0;
  double _liveCalories = 0;
  bool _tracking = false;
  double _livePace = 0; // m/s
  int _dailyGoal = 10000;
  Timer? _elapsedTimer;
  int _elapsedSeconds = 0;
  // Start countdown state
  Timer? _countdownTimer;
  bool _isCountingDown = false;
  int _countdownValue = 0;

  List<Activity> get activities => List.unmodifiable(_activities);
  int get liveSteps => _liveSteps;
  double get liveCalories => _liveCalories;
  bool get isTracking => _tracking;
  double get livePace => _livePace;
  int get dailyGoal => _dailyGoal;
  int get elapsedSeconds => _elapsedSeconds;
  bool get isCountingDown => _isCountingDown;
  int get countdownValue => _countdownValue;
  List<Position> get path => _recorder.path;
  Position? get currentPosition => _recorder.currentPosition;
  DateTime get _today => DateTime.now();

  Future<void> init() async {
    _activities
      ..clear()
      ..addAll(await _storage.loadActivities());
    if (_demoMode &&
        _activities.isEmpty &&
        !(await _storage.isDemoSeedSuppressed())) {
      final now = DateTime.now();
      final seeded = [
        Activity.create(
          name: 'Walking',
          metValue: 4.3,
          type: ActivityType.cardio,
          icon: '🚶‍♂️',
          date: now.subtract(const Duration(days: 1)),
          duration: 35,
          userWeight: 70,
          notes: 'Demo baseline · evening walk',
        ),
        Activity.create(
          name: 'Cycling',
          metValue: 6.0,
          type: ActivityType.cardio,
          icon: '🚴‍♂️',
          date: now.subtract(const Duration(days: 2)),
          duration: 42,
          userWeight: 70,
          notes: 'Demo baseline · commute ride',
        ),
        Activity.create(
          name: 'Yoga',
          metValue: 3.0,
          type: ActivityType.other,
          icon: '🧘‍♀️',
          date: now.subtract(const Duration(days: 4)),
          duration: 25,
          userWeight: 70,
          notes: 'Demo baseline · mobility session',
        ),
        Activity.create(
          name: 'Running',
          metValue: 9.8,
          type: ActivityType.cardio,
          icon: '🏃‍♂️',
          date: now.subtract(const Duration(days: 5)),
          duration: 18,
          userWeight: 70,
          notes: 'Demo baseline · interval run',
        ),
      ];
      _activities.addAll(seeded);
      for (final activity in seeded) {
        await _storage.saveActivity(activity);
      }
    }
    _dailyGoal = await _storage.getDailyStepsGoal();
    final savedPath = await _storage.loadPathForDate(_today);
    _recorder.seedPath(savedPath.map(
      (point) => Position(
        latitude: point.latitude,
        longitude: point.longitude,
        timestamp: point.timestamp,
        accuracy: 0,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      ),
    ));
    notifyListeners();
  }

  Future<void> startAutoTracking(UserProvider userProvider) async {
    if (userProvider.user == null) return;
    if (_tracking) return;
    await _recorder.start(userProvider.user!);
    _stepsSub?.cancel();
    _kcalSub?.cancel();
    _stepsSub = _recorder.stepsStream.listen((v) {
      _liveSteps = v;
      notifyListeners();
    });
    _kcalSub = _recorder.caloriesStream.listen((v) {
      _liveCalories = v;
      notifyListeners();
    });
    _paceSub = _recorder.paceStream.listen((v) {
      _livePace = v;
      notifyListeners();
    });
    // Update UI on current position updates (blue dot), including during warm-up
    _curPosSub?.cancel();
    _curPosSub = _recorder.currentPositionStream.listen((_) {
      notifyListeners();
    });
    _tracking = true;
    // Start elapsed timer
    _elapsedTimer?.cancel();
    _elapsedSeconds = 0;
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsedSeconds += 1;
      notifyListeners();
    });
  }

  /// Begin a visible countdown before starting tracking.
  Future<void> beginStartCountdown(UserProvider userProvider,
      {int seconds = 5}) async {
    if (_tracking || _isCountingDown) return;
    _isCountingDown = true;
    _countdownValue = seconds;
    notifyListeners();
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) async {
      _countdownValue -= 1;
      if (_countdownValue <= 0) {
        t.cancel();
        _countdownTimer = null;
        _isCountingDown = false;
        notifyListeners();
        await startAutoTracking(userProvider);
        return;
      }
      notifyListeners();
    });
  }

  void cancelCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _isCountingDown = false;
    _countdownValue = 0;
    notifyListeners();
  }

  Future<Activity?> stopAutoTracking({User? user}) async {
    cancelCountdown();
    final steps = _liveSteps;
    final calories = _liveCalories;
    final elapsed = _elapsedSeconds;

    final recordedPath = _recorder.path
        .map(
          (position) => PathPoint(
            latitude: position.latitude,
            longitude: position.longitude,
            timestamp: position.timestamp,
          ),
        )
        .toList();
    if (recordedPath.length >= 2) {
      await _storage.appendPathPoints(recordedPath);
    }

    await _recorder.stop();
    await _stepsSub?.cancel();
    await _kcalSub?.cancel();
    await _paceSub?.cancel();
    await _curPosSub?.cancel();
    _tracking = false;

    Activity? saved;
    if (user != null && (steps > 0 || elapsed >= 5)) {
      final durationMinutes = elapsed <= 60 ? 1 : (elapsed / 60).ceil();
      const metValue = 4.3; // walking, moderate pace
      final metEstimate = Activity.calculateCaloriesBurned(
        metValue,
        user.weight,
        durationMinutes,
      );
      saved = Activity(
        id: 'tracked-${DateTime.now().millisecondsSinceEpoch}',
        name: 'Tracked walk',
        metValue: metValue,
        type: ActivityType.cardio,
        icon: '🚶‍♂️',
        date: DateTime.now(),
        duration: durationMinutes,
        userWeight: user.weight,
        caloriesBurnt: calories > 0 ? calories : metEstimate,
        notes: '$steps steps recorded live',
      );
      await add(saved);
    }

    _liveSteps = 0;
    _liveCalories = 0;
    _livePace = 0;
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
    _elapsedSeconds = 0;
    notifyListeners();
    return saved;
  }

  Future<void> setDailyGoal(int steps) async {
    _dailyGoal = steps;
    await _storage.setDailyStepsGoal(steps);
    notifyListeners();
  }

  Future<void> add(Activity activity) async {
    _activities.add(activity);
    await _storage.saveActivity(activity);
    notifyListeners();
  }

  Future<void> remove(String id) async {
    _activities.removeWhere((a) => a.id == id);
    await _storage.deleteActivity(id);
    notifyListeners();
  }

  Future<void> eraseAllData() async {
    cancelCountdown();
    await _recorder.stop();
    await _stepsSub?.cancel();
    await _kcalSub?.cancel();
    await _paceSub?.cancel();
    await _curPosSub?.cancel();
    _tracking = false;
    _liveSteps = 0;
    _liveCalories = 0;
    _livePace = 0;
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
    _elapsedSeconds = 0;
    _activities.clear();
    _dailyGoal = 10000;
    _recorder.discardPath();
    await _storage.clearAllData(suppressDemoSeed: _demoMode);
    notifyListeners();
  }

  double get totalCaloriesToday {
    final today = DateTime.now();
    return _activities
        .where((a) =>
            a.date.year == today.year &&
            a.date.month == today.month &&
            a.date.day == today.day)
        .fold(0.0, (sum, a) => sum + a.caloriesBurnt);
  }

  double get totalCaloriesWeek {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    return _activities
        .where((a) => a.date.isAfter(cutoff))
        .fold(0.0, (sum, a) => sum + a.caloriesBurnt);
  }

  Future<List<PathPoint>> loadSavedPathForToday() =>
      _storage.loadPathForDate(_today);

  Future<void> clearPath() async {
    await _recorder.clearPath();
    await _storage.clearPathForDate(_today);
    notifyListeners();
  }
}
