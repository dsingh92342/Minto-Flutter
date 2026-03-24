import 'package:flutter/foundation.dart';
import 'package:vibration/vibration.dart';
import '../models/activity_data.dart';
import '../services/storage_service.dart';
import '../services/pedometer_service.dart';
import '../services/location_service.dart';
import 'package:geolocator/geolocator.dart';

class StepProvider with ChangeNotifier {
  final StorageService _storage = StorageService();
  final PedometerService _pedometer = PedometerService();

  int _todaySteps = 0;
  int _initialSteps = -1;
  List<ActivityData> _history = [];
  UserProfile? _profile;

  double _calories = 0;
  double _distance = 0;
  int _activeMinutes = 0;
  double _stepsPerMinute = 0;
  int _stepsInCurrentWindow = 0;
  DateTime? _windowStartTime;

  bool _isWorkoutActive = false;
  List<Position> _workoutPath = [];
  double _workoutDistance = 0;
  DateTime? _workoutStartTime;

  bool get isWorkoutActive => _isWorkoutActive;
  double get workoutDistance => _workoutDistance;
  List<Position> get workoutPath => _workoutPath;
  
  String get workoutDuration {
    if (_workoutStartTime == null) return "00:00";
    final diff = DateTime.now().difference(_workoutStartTime!);
    final mins = diff.inMinutes.toString().padLeft(2, '0');
    final secs = (diff.inSeconds % 60).toString().padLeft(2, '0');
    return "$mins:$secs";
  }

  int get todaySteps => _todaySteps;
  double get calories => _calories;
  double get distance => _distance;
  int get activeMinutes => _activeMinutes;
  double get stepsPerMinute => _stepsPerMinute;
  String get predictedGoalTime {
    if (_profile == null || _profile!.dailyStepGoal == 0 || _stepsPerMinute == 0) {
      return "N/A";
    }
    final remainingSteps = (_profile!.dailyStepGoal - _todaySteps).clamp(0, _profile!.dailyStepGoal);
    if (remainingSteps == 0) return "Goal Reached!";

    final minutesRemaining = remainingSteps / _stepsPerMinute;
    final hours = (minutesRemaining / 60).floor();
    final minutes = (minutesRemaining % 60).floor();

    if (hours > 0) {
      return "${hours}h ${minutes}m";
    } else {
      return "${minutes}m";
    }
  }
  List<ActivityData> get history => _history;
  UserProfile? get profile => _profile;

  StepProvider() {
    _init();
  }

  Future<void> _init() async {
    _profile = await _storage.loadProfile() ?? UserProfile(
      height: 175,
      weight: 70,
      age: 25,
      gender: 'Male',
      dailyStepGoal: 10000,
    );
    _history = await _storage.loadHistory();
    
    bool hasPermission = await _pedometer.checkPermission();
    if (hasPermission) {
      _pedometer.startListening((steps) {
        if (_initialSteps == -1) {
          _initialSteps = steps;
        }
        _todaySteps = steps; // Changed from steps - _initialSteps
        
        _calculateMetrics();
        _calculatePace();
        _checkMilestones();
        
        notifyListeners();
      });
    }
  }

  void _calculateMetrics() {
    if (_profile == null) {
      _calories = 0;
      _distance = 0;
      _activeMinutes = 0;
      return;
    }
    // Basic calculation: Steps * weight * coefficient
    _calories = _todaySteps * (_profile!.weight * 0.0005);

    // Stride length estimated as height * 0.415
    double strideLength = _profile!.height * 0.415 / 100; // in meters
    _distance = (_todaySteps * strideLength) / 1000; // in km

    _activeMinutes = (_todaySteps / 100).round(); // Simple estimation
  }

  void _calculatePace() {
    final now = DateTime.now();
    if (_windowStartTime == null || now.difference(_windowStartTime!).inMinutes >= 1) {
      // New 1-minute window
      if (_windowStartTime != null) {
        _stepsPerMinute = _stepsInCurrentWindow.toDouble();
      }
      _stepsInCurrentWindow = 0;
      _windowStartTime = now;
    } else {
      _stepsInCurrentWindow++;
    }
  }

  void _checkMilestones() {
    // Haptic Feedback for milestones
    if (_todaySteps > 0 && _todaySteps % 1000 == 0) {
      Vibration.vibrate(duration: 100);
    }
  }

  Future<void> updateProfile(UserProfile newProfile) async {
    _profile = newProfile;
    await _storage.saveProfile(newProfile);
    _calculateMetrics(); // Recalculate metrics with new profile data
    notifyListeners();
  }

  Future<void> saveTodayData() async {
    final todayData = ActivityData(
      date: DateTime.now(),
      steps: _todaySteps,
      calories: _calories,
      distance: _distance,
      activeMinutes: _activeMinutes,
    );
    _history.add(todayData);
    if (_history.length > 30) _history.removeAt(0);
    await _storage.saveHistory(_history);
    notifyListeners();
  }

  // GPS Workout Logic
  Future<void> startWorkout() async {
    final hasPermission = await LocationService().handlePermission();
    if (!hasPermission) return;

    _isWorkoutActive = true;
    _workoutPath = [];
    _workoutDistance = 0;
    _workoutStartTime = DateTime.now();
    
    LocationService().getPositionStream().listen((Position position) {
      if (!_isWorkoutActive) return;
      
      if (_workoutPath.isNotEmpty) {
        _workoutDistance += Geolocator.distanceBetween(
          _workoutPath.last.latitude,
          _workoutPath.last.longitude,
          position.latitude,
          position.longitude,
        );
      }
      _workoutPath.add(position);
      notifyListeners();
    });

    notifyListeners();
  }

  void stopWorkout() {
    _isWorkoutActive = false;
    // In a real app, we'd save this to a separate "Workouts" history
    notifyListeners();
  }
}
