import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'dart:math';
import '../utils/constants.dart';

class SensorService {
  /// Calculate G-force
  static double calculateGForce(double x, double y, double z) {
    try {
      final magnitude = sqrt((x * x) + (y * y) + (z * z));
      final gForce = magnitude / 9.81;
      return gForce;
    } catch (e) {
      debugPrint('SensorService.calculateGForce error: $e');
      return 0.0;
    }
  }

  /// Stream
  Stream<AccelerometerEvent> getAccelerometerStream() {
    try {
      return accelerometerEventStream();
    } catch (e) {
      debugPrint('SensorService.getAccelerometerStream error: $e');
      return const Stream.empty();
    }
  }

  /// ✅ FIXED (NO threshold param)
  static bool isAccelerometerDanger(
    double x,
    double y,
    double z,
  ) {
    final gForce = calculateGForce(x, y, z);

    debugPrint("G-FORCE: $gForce"); // optional debug

    return gForce > 1.8; // 🔥 demo-friendly
  }

  /// ✅ FIXED (removed threshold usage)
  Future<bool> detectSustainedAcceleration({
    required Duration duration,
  }) async {
    try {
      final endTime = DateTime.now().add(duration);
      int dangerReadings = 0;
      int totalReadings = 0;

      await for (final AccelerometerEvent event in accelerometerEventStream()) {
        totalReadings++;

        if (isAccelerometerDanger(
          event.x,
          event.y,
          event.z,
        )) {
          dangerReadings++;
        }

        if (DateTime.now().isAfter(endTime)) break;

        await Future.delayed(const Duration(milliseconds: 10));
      }

      if (totalReadings > 0) {
        final dangerRatio = dangerReadings / totalReadings;
        return dangerRatio > 0.5;
      }

      return false;
    } catch (e) {
      debugPrint('SensorService.detectSustainedAcceleration error: $e');
      return false;
    }
  }

  /// Format display
  String formatAccelerometerData(
    double x,
    double y,
    double z,
  ) {
    final gForce = calculateGForce(x, y, z);
    return 'G-Force: ${gForce.toStringAsFixed(2)}g';
  }

  /// Mock data
  static AccelerometerEvent getMockAccelerometerData({bool isDanger = false}) {
    if (isDanger) {
      return AccelerometerEvent(
        50.0 + (DateTime.now().millisecond % 20).toDouble(),
        60.0 + (DateTime.now().millisecond % 20).toDouble(),
        70.0 + (DateTime.now().millisecond % 20).toDouble(),
      );
    } else {
      return AccelerometerEvent(
        0.5 + (DateTime.now().millisecond % 5).toDouble(),
        0.5 + (DateTime.now().millisecond % 5).toDouble(),
        9.81,
      );
    }
  }
}