import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

/// Service for handling location tracking and retrieval
/// Uses the Geolocator plugin for real-time location updates
class LocationService {
  /// Request location permission
  /// Returns true if permission is granted
  Future<bool> requestLocationPermission() async {
    try {
      final status = await Permission.location.request();
      return status.isGranted;
    } catch (e) {
      debugPrint('LocationService.requestLocationPermission error: $e');
      return false;
    }
  }

  /// Check if location service is enabled
  Future<bool> isLocationServiceEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (e) {
      debugPrint('LocationService.isLocationServiceEnabled error: $e');
      return false;
    }
  }

  /// Enable location service (opens settings on Android)
  Future<bool> openLocationSettings() async {
    try {
      return await Geolocator.openLocationSettings();
    } catch (e) {
      debugPrint('LocationService.openLocationSettings error: $e');
      return false;
    }
  }

  /// Get current position
  /// Returns Position object with latitude and longitude
  Future<Position?> getCurrentLocation() async {
    try {
      // Check permission
      final hasPermission = await requestLocationPermission();
      if (!hasPermission) {
        debugPrint('LocationService: Location permission denied');
        return null;
      }

      // Check if location service is enabled
      final isEnabled = await isLocationServiceEnabled();
      if (!isEnabled) {
        debugPrint('LocationService: Location service is disabled');
        await openLocationSettings();
        return null;
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
        timeLimit: const Duration(seconds: 10),
      );

      return position;
    } catch (e) {
      debugPrint('LocationService.getCurrentLocation error: $e');
      return null;
    }
  }

  /// Get position stream with updates
  /// Returns a stream of Position objects
  Stream<Position> getPositionStream() {
    try {
      return Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          distanceFilter: 10, // Update when moved 10 meters
        ),
      );
    } catch (e) {
      debugPrint('LocationService.getPositionStream error: $e');
      return const Stream.empty();
    }
  }

  /// Format location as Google Maps link
  /// Example: https://maps.google.com/?q=23.1815,50.5859
  String getGoogleMapsLink(double latitude, double longitude) {
    return 'https://maps.google.com/?q=$latitude,$longitude';
  }

  /// Format location as readable string
  /// Example: "23.1815°N, 50.5859°E"
  String formatLocation(Position position) {
    final lat = position.latitude.toStringAsFixed(4);
    final lng = position.longitude.toStringAsFixed(4);
    final latDir = position.latitude >= 0 ? 'N' : 'S';
    final lngDir = position.longitude >= 0 ? 'E' : 'W';
    return '$lat° $latDir, $lng° $lngDir';
  }

  /// Calculate distance between two points (in meters)
  /// Uses Haversine formula
  double calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    try {
      return Geolocator.distanceBetween(lat1, lng1, lat2, lng2);
    } catch (e) {
      debugPrint('LocationService.calculateDistance error: $e');
      return 0.0;
    }
  }
}
