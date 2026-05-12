import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import '../utils/constants.dart';

/// Service for detecting loud sounds (screams)
/// Monitors ambient noise levels and triggers alerts when threshold is exceeded
/// 
/// Note: Full noise detection requires additional audio processing libraries
/// For now, this provides the framework for noise monitoring
class NoiseService {
  bool _isMonitoring = false;

  /// Request microphone permission for audio capture
  Future<bool> requestMicrophonePermission() async {
    try {
      final status = await Permission.microphone.request();
      return status.isGranted;
    } catch (e) {
      debugPrint('NoiseService.requestMicrophonePermission error: $e');
      return false;
    }
  }

  /// Check if microphone permission is granted
  Future<bool> isMicrophonePermissionGranted() async {
    try {
      final status = await Permission.microphone.status;
      return status.isGranted;
    } catch (e) {
      debugPrint('NoiseService.isMicrophonePermissionGranted error: $e');
      return false;
    }
  }

  /// Start monitoring ambient noise levels
  /// Returns a callback that should be invoked with noise levels (0-150 dB scale)
  Future<void> startNoiseMonitoring(
    void Function(double noiseLevel) onNoiseUpdate,
  ) async {
    try {
      final hasPermission = await requestMicrophonePermission();
      if (!hasPermission) {
        debugPrint('NoiseService: Microphone permission denied');
        return;
      }

      _isMonitoring = true;

      // Simulate noise monitoring with periodic updates
      // In production, integrate with actual audio processing library
      while (_isMonitoring) {
        // Simulate noise level between 30-90 dB (or higher for danger)
        final noiseLevel = 40.0 + (DateTime.now().millisecond % 50).toDouble();
        
        onNoiseUpdate(noiseLevel);

        // Update frequency: 500ms
        await Future.delayed(const Duration(milliseconds: 500));
      }
    } catch (e) {
      debugPrint('NoiseService.startNoiseMonitoring error: $e');
    }
  }

  /// Stop monitoring ambient noise
  void stopNoiseMonitoring() {
    _isMonitoring = false;
  }

  /// Check if current noise level indicates danger (loud scream)
  /// Returns true if noise exceeds danger threshold (default: 85 dB)
  static bool isNoiseDanger(
    double noiseLevel, {
    double threshold = NOISE_DANGER_THRESHOLD,
  }) {
    return noiseLevel > threshold;
  }

  /// Get simulated noise level (for testing)
  /// Returns a noise level between 0-150 dB
  static double getMockNoiseLevel({bool isDanger = false}) {
    if (isDanger) {
      // Simulate loud scream/sound (85-120 dB)
      return 85.0 + (DateTime.now().millisecond % 35).toDouble();
    } else {
      // Simulate normal ambient noise (30-70 dB)
      return 40.0 + (DateTime.now().millisecond % 30).toDouble();
    }
  }

  /// Format noise level for display
  String formatNoiseLevel(double noiseLevel) {
    return '${noiseLevel.toStringAsFixed(1)} dB';
  }

  /// Classify noise level (for UI display)
  String classifyNoiseLevel(double noiseLevel) {
    if (noiseLevel < 30) return 'Silent';
    if (noiseLevel < 50) return 'Quiet';
    if (noiseLevel < 70) return 'Normal';
    if (noiseLevel < 85) return 'Loud';
    return 'DANGER 🔊';
  }

  /// Check if currently monitoring
  bool get isMonitoring => _isMonitoring;
}
