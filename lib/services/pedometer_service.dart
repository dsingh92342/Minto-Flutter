import 'dart:async';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

class PedometerService {
  Stream<StepCount>? _stepCountStream;
  StreamSubscription<StepCount>? _subscription;

  Future<bool> checkPermission() async {
    final status = await Permission.activityRecognition.request();
    return status.isGranted;
  }

  void startListening(Function(int) onStepCount) {
    _stepCountStream = Pedometer.stepCountStream;
    _subscription = _stepCountStream?.listen((event) {
      onStepCount(event.steps);
    });
  }

  void stopListening() {
    _subscription?.cancel();
  }
}
