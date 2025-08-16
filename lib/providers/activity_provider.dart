import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:geolocator/geolocator.dart';

import '../models/activity.dart';
import '../models/path_point.dart';
import '../services/local_storage_service.dart';
import '../services/activity_recorder_service.dart';
import 'user_provider.dart';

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
    _dailyGoal = await _storage.getDailyStepsGoal();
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
    // Persist new path points every 10 updates
    int counter = 0;
    Geolocator.getPositionStream().listen((pos) async {
      counter++;
      if (counter % 10 == 0 && _recorder.path.isNotEmpty) {
        final list = _recorder.path;
        final start = list.length > 10 ? list.length - 10 : 0;
        final tail = list.sublist(start);
        final pts = tail
            .map((e) => PathPoint(
                  latitude: e.latitude,
                  longitude: e.longitude,
                  timestamp: e.timestamp,
                ))
            .toList();
        await _storage.appendPathPoints(pts);
      }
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

  Future<void> stopAutoTracking() async {
  // Stop any pending countdown
  cancelCountdown();
    await _recorder.stop();
    await _stepsSub?.cancel();
    await _kcalSub?.cancel();
    await _paceSub?.cancel();
    await _curPosSub?.cancel();
    _tracking = false;
    // Reset live metrics so calories only show while active
    _liveCalories = 0;
    _livePace = 0;
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
    _elapsedSeconds = 0;
    notifyListeners();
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

  double get totalCaloriesToday {
    final today = DateTime.now();
    return _activities
        .where((a) =>
            a.date.year == today.year &&
            a.date.month == today.month &&
            a.date.day == today.day)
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
