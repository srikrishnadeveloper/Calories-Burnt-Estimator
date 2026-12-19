import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pedometer/pedometer.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../models/user.dart';

// CALORIES_DEMO is an explicit credential-free review mode for web builds.
// It simulates a short walk so portfolio/review captures do not depend on
// device motion sensors; leave it unset for normal tracking.
const _demoMode = String.fromEnvironment('CALORIES_DEMO') == 'true';

class ActivityRecorderService {
  StreamSubscription<StepCount>? _stepSub;
  StreamSubscription<Position>? _posSub;
  StreamSubscription<Position>? _seedWatcher;
  Timer? _warmupTimer;
  StreamSubscription<UserAccelerometerEvent>? _userAccSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;
  Timer? _imuDecayTimer;
  Timer? _demoTimer;

  int _baselineSteps = 0;
  int _todaySteps = 0;
  int _prevTodaySteps = 0;
  int _liveDemoTick = 0;
  DateTime? _lastStepTime;
  // distance and timestamps can be added later if needed

  final _stepsCtrl = StreamController<int>.broadcast();
  final _caloriesCtrl = StreamController<double>.broadcast();
  final _paceCtrl = StreamController<double>.broadcast(); // meters/second
  final List<Position> _path = [];
  bool _paused = false;
  bool _warmupDone = false;
  final List<Position> _warmupBuffer = [];
  final _currentPosCtrl = StreamController<Position>.broadcast();
  Position? _currentPos;
  bool _imuMoving = false;

  bool get _stepsRecentlyActive {
    if (_lastStepTime == null) return false;
    return DateTime.now().difference(_lastStepTime!).inSeconds < 8; // 8s window
  }

  bool get _isMoving => _stepsRecentlyActive || _imuMoving;

  void _touchImuMovement({int decayMs = 3000}) {
    _imuMoving = true;
    _imuDecayTimer?.cancel();
    _imuDecayTimer = Timer(Duration(milliseconds: decayMs), () {
      _imuMoving = false;
    });
  }

  Stream<int> get stepsStream => _stepsCtrl.stream;
  Stream<double> get caloriesStream => _caloriesCtrl.stream;
  Stream<double> get paceStream => _paceCtrl.stream;
  Stream<Position> get currentPositionStream => _currentPosCtrl.stream;
  Position? get currentPosition => _currentPos;
  List<Position> get path => List.unmodifiable(_path);
  bool get isPaused => _paused;

  void seedPath(Iterable<Position> items) {
    _path
      ..clear()
      ..addAll(items);
  }

  Future<void> start(User user) async {
    if (_demoMode) {
      _startDemo(user);
      return;
    }

    // Request permissions: activity recognition and location (for speed/accuracy perks)
    await _ensurePermissions();

    // Prime with last known/current location so UI can center immediately.
    // Each session starts from a clean sensor baseline and route; persisted
    // history is restored by the provider only until a new session begins.
    _baselineSteps = 0;
    _todaySteps = 0;
    _prevTodaySteps = 0;
    _lastStepTime = null;
    _paused = false;
    _path.clear();
    await _primeCurrentLocation();
    _warmupDone = false;
    _warmupBuffer.clear();

    // Setup pedometer
    _stepSub?.cancel();
    _stepSub = Pedometer.stepCountStream.listen((event) {
      // event.steps is since boot; derive session/today delta lazily
      if (_baselineSteps == 0) {
        _baselineSteps = event.steps;
      }
      final totalSinceStart = event.steps - _baselineSteps;
      if (totalSinceStart < 0) {
        // Sensor reset
        _baselineSteps = event.steps;
        _todaySteps = 0;
        _prevTodaySteps = 0;
      } else {
        _todaySteps = totalSinceStart;
      }
      if (_todaySteps > _prevTodaySteps) {
        _lastStepTime = DateTime.now();
        _touchImuMovement();
      }
      _prevTodaySteps = _todaySteps;
      _stepsCtrl.add(_todaySteps);

      final kcal = _estimateCalories(
          userWeightKg: user.weight, steps: _todaySteps, heightCm: user.height);
      _caloriesCtrl.add(kcal);
    }, onError: (e) {
      if (kDebugMode) debugPrint('Pedometer error: $e');
    });

    // Location stream for live updates
    final hasLoc = await Geolocator.isLocationServiceEnabled();
    if (!hasLoc) {
      // Try to prompt user to enable location services
      await Geolocator.openLocationSettings();
    }
    final enabledNow = await Geolocator.isLocationServiceEnabled();
    if (enabledNow) {
      final locPerm = await Geolocator.checkPermission();
      if (locPerm == LocationPermission.always ||
          locPerm == LocationPermission.whileInUse) {
        _posSub?.cancel();
        // Platform-tuned settings to improve accuracy and responsiveness
        final LocationSettings settings = kIsWeb
            ? const LocationSettings(
                accuracy: LocationAccuracy.bestForNavigation,
                distanceFilter: 1,
              )
            : Platform.isAndroid
                ? AndroidSettings(
                    accuracy: LocationAccuracy.bestForNavigation,
                    distanceFilter: 1,
                    intervalDuration: Duration(seconds: 1),
                    forceLocationManager: false, // prefer FusedProvider
                  )
                : Platform.isIOS
                    ? AppleSettings(
                        accuracy: LocationAccuracy.bestForNavigation,
                        activityType: ActivityType.fitness,
                        pauseLocationUpdatesAutomatically: true,
                        showBackgroundLocationIndicator: false,
                        distanceFilter: 1,
                      )
                    : const LocationSettings(
                        accuracy: LocationAccuracy.bestForNavigation,
                        distanceFilter: 1,
                      );

        _posSub = Geolocator.getPositionStream(locationSettings: settings)
            .listen((pos) {
          // Always update current position for UI
          _currentPos = pos;
          _currentPosCtrl.add(pos);

          if (_paused) return;
          if (!_warmupDone) {
            // buffer during warm-up; do not record path yet
            _warmupBuffer.add(pos);
            return;
          }

          // Only record path when moving (steps or IMU)
          if (!_isMoving) {
            return;
          }

          // After warm-up, record into path and compute pace
          if (_path.isNotEmpty) {
            final last = _path.last;
            final currentTs = pos.timestamp;
            final lastTs = last.timestamp;
            final dt = currentTs.difference(lastTs).inMilliseconds;
            if (dt > 0) {
              final d = Geolocator.distanceBetween(
                  last.latitude, last.longitude, pos.latitude, pos.longitude);
              final pace = d / (dt / 1000.0); // m/s
              _paceCtrl.add(pace);
            }
          }
          _path.add(pos);
        }, onError: (e) {
          if (kDebugMode) debugPrint('Location stream error: $e');
        });

        // Start 5-second warm-up window
        _warmupTimer?.cancel();
        _warmupTimer = Timer(const Duration(seconds: 5), () {
          _warmupDone = true;
          if (_warmupBuffer.isNotEmpty) {
            // Pick the most precise point from warm-up (lowest accuracy)
            Position best = _warmupBuffer.first;
            for (final p in _warmupBuffer) {
              if (p.accuracy < best.accuracy) best = p;
            }
            _path.add(best);
          }
          _warmupBuffer.clear();
        });
      }
    }

    // IMU streams for movement detection fallback/complement
    _userAccSub?.cancel();
    _userAccSub = userAccelerometerEventStream().listen((e) {
      final mag = math.sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
      // Threshold tuned to flag walking motion without being too sensitive
      if (mag > 0.8) {
        _touchImuMovement();
      }
    });

    _gyroSub?.cancel();
    _gyroSub = gyroscopeEventStream().listen((g) {
      final ang = math.sqrt(g.x * g.x + g.y * g.y + g.z * g.z);
      if (ang > 0.5) {
        _touchImuMovement();
      }
    });
  }

  Position _demoPosition(int tick) {
    return Position(
      latitude: 11.0168 + tick * 0.000028,
      longitude: 76.9558 + tick * 0.000018,
      timestamp: DateTime.now(),
      accuracy: 4.5,
      altitude: 431,
      altitudeAccuracy: 3,
      heading: 52,
      headingAccuracy: 8,
      speed: 1.35,
      speedAccuracy: 0.2,
      isMocked: true,
    );
  }

  void _startDemo(User user) {
    _todaySteps = 0;
    _prevTodaySteps = 0;
    _liveDemoTick = 0;
    final initial = _demoPosition(0);
    _currentPos = initial;
    _path
      ..clear()
      ..add(initial);
    _currentPosCtrl.add(initial);

    _demoTimer?.cancel();
    _demoTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _liveDemoTick += 1;
      final pos = _demoPosition(_liveDemoTick);
      _currentPos = pos;
      _currentPosCtrl.add(pos);
      if (_paused) return;

      _todaySteps += 2;
      _prevTodaySteps = _todaySteps;
      _lastStepTime = DateTime.now();
      _touchImuMovement();
      _stepsCtrl.add(_todaySteps);
      _caloriesCtrl.add(_estimateCalories(
        userWeightKg: user.weight,
        steps: _todaySteps,
        heightCm: user.height,
      ));
      _paceCtrl.add(1.3 + math.sin(_liveDemoTick / 4) * 0.18);
      _path.add(pos);
    });
  }

  Future<void> stop() async {
    await _stepSub?.cancel();
    await _posSub?.cancel();
    await _seedWatcher?.cancel();
    _demoTimer?.cancel();
    _warmupTimer?.cancel();
    await _userAccSub?.cancel();
    await _gyroSub?.cancel();
    _imuDecayTimer?.cancel();
    _warmupBuffer.clear();
    _stepSub = null;
    _posSub = null;
    _seedWatcher = null;
    _demoTimer = null;
    _warmupTimer = null;
    _userAccSub = null;
    _gyroSub = null;
    _imuDecayTimer = null;
  }

  void dispose() {
    stop();
    _stepsCtrl.close();
    _caloriesCtrl.close();
    _paceCtrl.close();
    _currentPosCtrl.close();
  }

  void pause() {
    _paused = true;
  }

  void resume() {
    _paused = false;
  }

  Future<void> _ensurePermissions() async {
    // Request ACTIVITY_RECOGNITION (Android 10+)
    final activityStatus = await Permission.activityRecognition.status;
    if (!activityStatus.isGranted) {
      await Permission.activityRecognition.request();
    }
    // For location, request gracefully but do not hard fail if denied.
    final locPerm = await Geolocator.checkPermission();
    if (locPerm == LocationPermission.denied) {
      await Geolocator.requestPermission();
    }
    if (locPerm == LocationPermission.deniedForever) {
      // Prompt app settings if permanently denied
      await Geolocator.openAppSettings();
    }
  }

  Future<void> _primeCurrentLocation() async {
    try {
      Position? pos = await Geolocator.getLastKnownPosition();
      pos ??= await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      // For priming, expose as current position but don't record into path
      _currentPos = pos;
      _currentPosCtrl.add(pos);
    } catch (_) {
      // ignore if we cannot fetch immediately
    }
  }

  void discardPath() {
    _path.clear();
    _warmupBuffer.clear();
    _warmupDone = false;
    _currentPos = null;
  }

  Future<void> clearPath() async {
    // Clear recorded path and restart a warm-up window to acquire a precise fix
    _path.clear();
    _warmupDone = false;
    _warmupBuffer.clear();
    _warmupTimer?.cancel();
    _warmupTimer = Timer(const Duration(seconds: 5), () {
      _warmupDone = true;
      if (_warmupBuffer.isNotEmpty) {
        Position best = _warmupBuffer.first;
        for (final p in _warmupBuffer) {
          if (p.accuracy < best.accuracy) best = p;
        }
        _path.add(best);
        // Nudge UI listeners so they rebuild and show the blue dot again
        _currentPosCtrl.add(best);
      }
      _warmupBuffer.clear();
    });
  }

  // Heuristic: ~0.04 kcal per step at 70kg; scale linearly with body weight.
  double _estimateCalories(
      {required double userWeightKg,
      required int steps,
      required double heightCm}) {
    // coefficient chosen so 70kg -> 0.04 kcal/step
    final kcalPerStep = (0.04 / 70.0) * userWeightKg;
    return steps * kcalPerStep;
  }
}
