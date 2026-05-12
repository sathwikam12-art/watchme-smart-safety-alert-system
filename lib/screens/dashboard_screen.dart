import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';
import '../models/contact_model.dart';
import '../services/auth_service.dart';
import '../services/location_service.dart';
import '../services/sensor_service.dart';
import '../services/noise_service.dart';
import '../services/sms_service.dart';
import '../utils/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// Main dashboard screen for the WatchMe app
/// Displays real-time sensor data, location, contacts, and alert history
class DashboardScreen extends StatefulWidget {
  final VoidCallback onLogout;

  const DashboardScreen({required this.onLogout, super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Services
  late LocationService _locationService;
  late SensorService _sensorService;
  late NoiseService _noiseService;
  late SMSService _smsService;
  late AuthService _authService;
  late SharedPreferences _prefs;

  // State variables
  String _status = STATUS_SAFE;
  Position? _currentPosition;
  double _currentGForce = 0.0;
  double _currentNoiseLevel = 45.0;
  List<ContactModel> _emergencyContacts = [];
  List<Map<String, dynamic>> _alertHistory = [];

  StreamSubscription? _accelerometerSubscription;
  StreamSubscription? _locationSubscription;
  Timer? _dangerDetectionTimer;

  bool _isDangerDetected = false;
  DateTime? _dangerStartTime;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  /// Initialize all services
  Future<void> _initializeServices() async {
    _locationService = LocationService();
    _sensorService = SensorService();
    _noiseService = NoiseService();
    _smsService = SMSService();
    _authService = AuthService();

    _prefs = await SharedPreferences.getInstance();

    // Load emergency contacts
    await _loadEmergencyContacts();

    // Load alert history
    await _loadAlertHistory();

    // Request permissions
    await _locationService.requestLocationPermission();
    await _noiseService.requestMicrophonePermission();

    // Start monitoring
    _startLocationMonitoring();
    _startAccelerometerMonitoring();
    _startNoiseMonitoring();

    // Get initial location
    await _updateCurrentLocation();
  }

  /// Start monitoring location changes
  void _startLocationMonitoring() {
    _locationSubscription = _locationService.getPositionStream().listen(
      (position) {
        if (mounted) {
          setState(() => _currentPosition = position);
        }
      },
      onError: (e) => debugPrint('Location stream error: $e'),
    );
  }

  /// Start monitoring accelerometer data
  void _startAccelerometerMonitoring() {
    _accelerometerSubscription = _sensorService.getAccelerometerStream().listen(
      (event) {
        _currentGForce = SensorService.calculateGForce(event.x, event.y, event.z);

        if (mounted) {
          setState(() {});
        }

        // Check for high G-force
        if (SensorService.isAccelerometerDanger(event.x, event.y, event.z)) {
          _handleDangerDetection('accelerometer');
        } else {
          _resetDangerDetection();
        }
      },
      onError: (e) => debugPrint('Accelerometer stream error: $e'),
    );
  }

  /// Start monitoring noise levels
  void _startNoiseMonitoring() async {
    // Simulate noise monitoring
    Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_isDangerDetected) {
        _currentNoiseLevel = NoiseService.getMockNoiseLevel(isDanger: true);
      } else {
        _currentNoiseLevel = NoiseService.getMockNoiseLevel(isDanger: false);
      }

      setState(() {});

      // Check for loud scream
      if (NoiseService.isNoiseDanger(_currentNoiseLevel)) {
        _handleDangerDetection('noise');
      }
    });
  }

  /// Handle danger detection
  void _handleDangerDetection(String source) {
    if (!_isDangerDetected) {
      _isDangerDetected = true;
      _dangerStartTime = DateTime.now();

      if (mounted) {
        setState(() => _status = STATUS_DETECTING);
      }

      // Start countdown timer for 3 seconds
      _dangerDetectionTimer?.cancel();
      _dangerDetectionTimer = Timer(Duration(seconds: DANGER_CONFIRMATION_DURATION.toInt()), () {
        _triggerEmergencyAlert(source);
      });
    }
  }

  /// Reset danger detection
  void _resetDangerDetection() {
    if (_isDangerDetected) {
      final elapsed = DateTime.now().difference(_dangerStartTime ?? DateTime.now()).inSeconds;
      if (elapsed < DANGER_CONFIRMATION_DURATION) {
        _isDangerDetected = false;
        _dangerDetectionTimer?.cancel();

        if (mounted) {
          setState(() => _status = STATUS_SAFE);
        }
      }
    }
  }

  /// Calculate ML threat score
  double _calculateThreatScore() {
    final gForceTerm =
        ML_G_FORCE_COEFFICIENT * _currentGForce;
    final noiseTerm = ML_NOISE_COEFFICIENT *
        (_currentNoiseLevel / 100.0);
    final voiceFlag = _isDangerDetected ? 1.0 : 0.0;
    final voiceTerm = ML_VOICE_FLAG_COEFFICIENT * voiceFlag;

    return gForceTerm + noiseTerm + voiceTerm + ML_BIAS;
  }

  /// Trigger emergency alert
  Future<void> _triggerEmergencyAlert(String source) async {
    if (_emergencyContacts.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ No emergency contacts. Add contacts first.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    // Update location before sending alert
    await _updateCurrentLocation();

    if (_currentPosition == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ Location not available. Try again.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    // Get Google Maps link
    final mapsLink = _locationService.getGoogleMapsLink(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
    );

    // Send emergency SMS
    final smsSent = await _smsService.sendEmergencyAlert(
      contacts: _emergencyContacts,
      googleMapsLink: mapsLink,
    );

    if (mounted) {
      if (smsSent > 0) {
        setState(() => _status = STATUS_DANGER);

        // Show success dialog
        _showAlertDialog(
          '🚨 ALERT SENT',
          'Emergency alert sent to $smsSent contact(s).\n\n📍 Location: ${_locationService.formatLocation(_currentPosition!)}',
        );
      }

      _isDangerDetected = false;
      _dangerStartTime = null;

      // Reset status after 5 seconds
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) {
          setState(() => _status = STATUS_SAFE);
        }
      });
    }
  }

  /// Update current location
  Future<void> _updateCurrentLocation() async {
    try {
      final position = await _locationService.getCurrentLocation();
      if (position != null && mounted) {
        setState(() => _currentPosition = position);
      }
    } catch (e) {
      debugPrint('Error updating location: $e');
    }
  }

  /// Load emergency contacts from storage
  Future<void> _loadEmergencyContacts() async {
    try {
      final contactsJson = _prefs.getString(PREF_EMERGENCY_CONTACTS) ?? '[]';
      final List<dynamic> list = jsonDecode(contactsJson);
      final contacts =
          list.map((item) => ContactModel.fromJson(item)).toList();

      if (mounted) {
        setState(() => _emergencyContacts = contacts);
      }
    } catch (e) {
      debugPrint('Error loading contacts: $e');
    }
  }

  /// Save emergency contacts to storage
  Future<void> _saveEmergencyContacts() async {
    try {
      final contactsJson =
          jsonEncode(_emergencyContacts.map((c) => c.toJson()).toList());
      await _prefs.setString(PREF_EMERGENCY_CONTACTS, contactsJson);
    } catch (e) {
      debugPrint('Error saving contacts: $e');
    }
  }

  /// Load alert history from storage
  Future<void> _loadAlertHistory() async {
    try {
      final history = await _smsService.getAlertHistory();
      if (mounted) {
        setState(() => _alertHistory = history);
      }
    } catch (e) {
      debugPrint('Error loading alert history: $e');
    }
  }

  /// Add new emergency contact
  void _addContact() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(COLOR_SURFACE),
        title: const Text('Add Emergency Contact'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: const TextStyle(color: Color(COLOR_TEXT)),
              decoration: InputDecoration(
                label: const Text('Name'),
                labelStyle:
                    const TextStyle(color: Color(COLOR_TEXT_SECONDARY)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              style: const TextStyle(color: Color(COLOR_TEXT)),
              decoration: InputDecoration(
                label: const Text('Phone Number'),
                labelStyle:
                    const TextStyle(color: Color(COLOR_TEXT_SECONDARY)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty &&
                  phoneController.text.isNotEmpty) {
                setState(() {
                  _emergencyContacts.add(
                    ContactModel(
                      name: nameController.text,
                      phone: phoneController.text,
                    ),
                  );
                });

                _saveEmergencyContacts();

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ Contact added successfully'),
                    backgroundColor: Colors.green,
                  ),
                );

                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(COLOR_PRIMARY),
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  /// Delete emergency contact
  void _deleteContact(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(COLOR_SURFACE),
        title: const Text('Delete Contact?'),
        content: Text(
          'Are you sure you want to delete ${_emergencyContacts[index].name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => _emergencyContacts.removeAt(index));
              _saveEmergencyContacts();
              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✅ Contact deleted successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(COLOR_DANGER),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  /// Show alert dialog
  void _showAlertDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(COLOR_SURFACE),
        title: Text(title),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(COLOR_PRIMARY),
            ),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Logout
  Future<void> _logout() async {
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: const Color(COLOR_SURFACE),
      title: const Text('Logout?'),
      content: const Text('Are you sure you want to logout?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(COLOR_DANGER),
          ),
          onPressed: () async {
            // Close the dialog first
            Navigator.pop(dialogContext);

            // Perform logout
            await _authService.logout();

            // Ensure widget is still mounted
            if (!mounted) return;

            // Trigger logout callback
            widget.onLogout();
          },
          child: const Text('Logout'),
        ),
      ],
    ),
  );
}

  @override
  void dispose() {
    _accelerometerSubscription?.cancel();
    _locationSubscription?.cancel();
    _dangerDetectionTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(COLOR_BACKGROUND),
      appBar: AppBar(
        backgroundColor: Color(COLOR_SURFACE),
        elevation: 4,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              APP_NAME,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(COLOR_TEXT),
              ),
            ),
            Text(
              'Smart Safety Alert System',
              style: TextStyle(
                fontSize: 12,
                color: Color(COLOR_TEXT_SECONDARY),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            color: Color(COLOR_PRIMARY),
            onPressed: _logout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(STANDARD_PADDING),
        child: Column(
          children: [
            // ========== STATUS INDICATOR ==========
            Card(
              color: Color(COLOR_SURFACE),
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(BORDER_RADIUS),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: _status == STATUS_SAFE
                            ? Color(COLOR_SUCCESS).withValues(alpha: 0.2)
                            : _status == STATUS_DANGER
                                ? Color(COLOR_DANGER).withValues(alpha: 0.2)
                                : Color(COLOR_WARNING).withValues(alpha: 0.2),
                        border: Border.all(
                          color: _status == STATUS_SAFE
                              ? Color(COLOR_SUCCESS)
                              : _status == STATUS_DANGER
                                  ? Color(COLOR_DANGER)
                                  : Color(COLOR_WARNING),
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _status,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _status == STATUS_SAFE
                              ? Color(COLOR_SUCCESS)
                              : _status == STATUS_DANGER
                                  ? Color(COLOR_DANGER)
                                  : Color(COLOR_WARNING),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Sensor Data
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // G-Force
                        Expanded(
                          child: _buildSensorCard(
                            icon: Icons.speed,
                            label: 'G-Force',
                            value: '${_currentGForce.toStringAsFixed(2)}g',
                            color: _currentGForce > ACCELEROMETER_DANGER_THRESHOLD
                                 ? Colors.red
                                 : Colors.green,

                            isWarning: _currentGForce > ACCELEROMETER_DANGER_THRESHOLD,
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Noise Level
                        Expanded(
                          child: _buildSensorCard(
                            icon: Icons.volume_up,
                            label: 'Sound',
                            value: '${_currentNoiseLevel.toStringAsFixed(1)}dB',
                            color: NoiseService.isNoiseDanger(
                              _currentNoiseLevel)
                                ? Colors.red
                                : Colors.green,
                            isWarning:
                                NoiseService.isNoiseDanger(
                              _currentNoiseLevel),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // ML Threat Score
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Color(COLOR_PRIMARY).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Color(COLOR_PRIMARY),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.psychology,
                            color: Color(COLOR_PRIMARY),
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'ML Threat Score',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(COLOR_TEXT_SECONDARY),
                                  ),
                                ),
                                Text(
                                  (_calculateThreatScore().abs()).toStringAsFixed(3),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(COLOR_TEXT),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ========== SOS BUTTON ==========
            ElevatedButton(
              onPressed: () => _triggerEmergencyAlert('manual_sos'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(COLOR_DANGER),
                padding: const EdgeInsets.symmetric(
                  horizontal: 48,
                  vertical: 24,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                elevation: 8,
              ),
              child: Column(
                children: [
                  const Icon(Icons.emergency, size: 48, color: Colors.white),
                  const SizedBox(height: 8),
                  const Text(
                    'SOS',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Tap to send emergency alert',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ========== LOCATION SECTION ==========
            Card(
              color: Color(COLOR_SURFACE),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(BORDER_RADIUS),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Color(COLOR_PRIMARY),
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Live Location',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(COLOR_TEXT),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_currentPosition != null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '📍 ${_locationService.formatLocation(_currentPosition!)}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(COLOR_TEXT),
                              fontFamily: 'monospace',
                            ),
                          ),
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: () {
                              // Open maps link
                              final mapsLink = _locationService.getGoogleMapsLink(
                                _currentPosition!.latitude,
                                _currentPosition!.longitude,
                              );
                              debugPrint('Opening map with: $mapsLink');
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Color(COLOR_PRIMARY).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Color(COLOR_PRIMARY),
                                ),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.map,
                                    color: Color(COLOR_PRIMARY),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Open in Google Maps',
                                    style: TextStyle(
                                      color: Color(COLOR_PRIMARY),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Color(COLOR_WARNING).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.my_location,
                              color: Color(COLOR_WARNING),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Fetching location...',
                              style: TextStyle(
                                color: Color(COLOR_WARNING),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _updateCurrentLocation,
                        label: const Text('Update Location'),
                        icon: const Icon(Icons.refresh),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(COLOR_PRIMARY),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ========== EMERGENCY CONTACTS ==========
            Card(
              color: Color(COLOR_SURFACE),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(BORDER_RADIUS),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.contacts,
                              color: Color(COLOR_PRIMARY),
                              size: 24,
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Emergency Contacts',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(COLOR_TEXT),
                              ),
                            ),
                          ],
                        ),
                        ElevatedButton.icon(
                          onPressed: _addContact,
                          icon: const Icon(Icons.add),
                          label: const Text('Add'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(COLOR_PRIMARY),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_emergencyContacts.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Color(COLOR_WARNING).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Color(COLOR_WARNING),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: Color(COLOR_WARNING),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'No contacts added. Add emergency contacts to receive alerts.',
                                style: TextStyle(
                                  color: Color(COLOR_WARNING),
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Column(
                        children: List.generate(
                          _emergencyContacts.length,
                          (index) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Color(COLOR_PRIMARY).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _emergencyContacts[index].name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Color(COLOR_TEXT),
                                          ),
                                        ),
                                        Text(
                                          _emergencyContacts[index].phone,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color:
                                                Color(COLOR_TEXT_SECONDARY),
                                            fontFamily: 'monospace',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => _deleteContact(index),
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Color(COLOR_DANGER),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ========== ALERT HISTORY ==========
            Card(
              color: Color(COLOR_SURFACE),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(BORDER_RADIUS),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.history,
                          color: Color(COLOR_PRIMARY),
                          size: 24,
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Alert History',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(COLOR_TEXT),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_alertHistory.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Color(COLOR_SUCCESS).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Color(COLOR_SUCCESS),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Color(COLOR_SUCCESS),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'No alerts sent yet. Stay safe!',
                              style: TextStyle(
                                color: Color(COLOR_SUCCESS),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      SizedBox(
                        height: 300,
                        child: ListView.builder(
                          itemCount: _alertHistory.length,
                          reverse: true,
                          itemBuilder: (context, index) {
                            final alert =
                                _alertHistory[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: alert['status'] ==
                                        'sent'
                                    ? Color(COLOR_SUCCESS)
                                        .withValues(alpha: 0.1)
                                    : Color(COLOR_DANGER)
                                        .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: alert['status'] ==
                                          'sent'
                                      ? Color(COLOR_SUCCESS)
                                      : Color(COLOR_DANGER),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    alert['status'] == 'sent'
                                        ? Icons
                                            .check_circle
                                        : Icons.error,
                                    color: alert['status'] ==
                                            'sent'
                                        ? Color(COLOR_SUCCESS)
                                        : Color(COLOR_DANGER),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          alert['timestamp'],
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight:
                                                FontWeight.bold,
                                            color:
                                                Color(COLOR_TEXT),
                                            fontFamily:
                                                'monospace',
                                          ),
                                        ),
                                        Text(
                                          '📱 ${alert['phone']}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(
                                                COLOR_TEXT_SECONDARY),
                                            fontFamily:
                                                'monospace',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  /// Build sensor data card
  Widget _buildSensorCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    bool isWarning = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(COLOR_TEXT_SECONDARY),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
