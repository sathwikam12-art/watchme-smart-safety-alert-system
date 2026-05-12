import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dashboard_screen.dart';
import '../services/auth_service.dart';
import '../utils/constants.dart';

/// Login screen for user authentication
/// Allows users to enter mobile number and verify OTP
/// Uses simulated OTP (123456) for demo purposes
class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;

  const LoginScreen({required this.onLoginSuccess, super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final AuthService _authService;
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  bool _isPhoneStep = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _authService = AuthService();
    _initializeAuthService();
  }

  Future<void> _initializeAuthService() async {
    await _authService.initialize();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  /// Handle phone number submission
  Future<void> _handlePhoneSubmit() async {
    final phone = _phoneController.text.trim();

    if (phone.isEmpty) {
      setState(() => _errorMessage = 'Please enter your phone number');
      return;
    }

    if (phone.length < 10) {
      setState(() => _errorMessage = 'Please enter a valid phone number');
      return;
    }

    setState(() {
      _isPhoneStep = false;
      _errorMessage = null;
    });

    _showOTPInfo();
  }

  /// Handle OTP verification
  Future<void> _handleOTPVerify() async {
    final otp = _otpController.text.trim();
    final phone = _phoneController.text.trim();

    if (otp.isEmpty) {
      setState(() => _errorMessage = 'Please enter OTP');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final success = await _authService.loginWithOTP(phone, otp);

      if (!mounted) return;

      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const DashboardScreen(onLogout: SizedBox.shrink),
          ),
        );
      } else {
        setState(() {
          _errorMessage = 'Invalid OTP. Try again with OTP: 123456';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error: $e';
          _isLoading = false;
        });
      }
    }
  }

  /// Show OTP info dialog
  void _showOTPInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(COLOR_SURFACE),
        title: const Text('OTP Sent'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('OTP has been sent to your phone.'),
            SizedBox(height: 16),
            Text(
              'Demo OTP: 123456',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'This is a simulated OTP for demo purposes.',
              style: TextStyle(fontSize: 12, color: Color(COLOR_TEXT_SECONDARY)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(COLOR_BACKGROUND),
      body: SingleChildScrollView(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: const [
                    Icon(
                      Icons.security,
                      size: 80,
                      color: Color(COLOR_PRIMARY),
                    ),
                    SizedBox(height: 20),
                    Text(
                      APP_NAME,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(COLOR_TEXT),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      APP_SUBTITLE,
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(COLOR_TEXT_SECONDARY),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Card(
                  color: const Color(COLOR_SURFACE),
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(BORDER_RADIUS),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isPhoneStep ? 'Enter Phone Number' : 'Enter OTP',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(COLOR_TEXT),
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (_isPhoneStep)
                          const Text(
                            'We\'ll send you an OTP for verification',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(COLOR_TEXT_SECONDARY),
                            ),
                          )
                        else
                          const Text(
                            'Enter the OTP sent to your phone',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(COLOR_TEXT_SECONDARY),
                            ),
                          ),
                        const SizedBox(height: 24),
                        if (_errorMessage != null)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(COLOR_DANGER).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(COLOR_DANGER),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: Color(COLOR_DANGER),
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: const TextStyle(
                                      color: Color(COLOR_TEXT),
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (_errorMessage != null) const SizedBox(height: 20),
                        if (_isPhoneStep)
                          TextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            style: const TextStyle(color: Color(COLOR_TEXT)),
                            decoration: InputDecoration(
                              label: const Text('Phone Number'),
                              labelStyle: const TextStyle(
                                color: Color(COLOR_TEXT_SECONDARY),
                              ),
                              hintText: '+1 (555) 123-4567',
                              hintStyle: const TextStyle(
                                color: Color(COLOR_TEXT_SECONDARY),
                              ),
                              prefixIcon: const Icon(
                                Icons.phone,
                                color: Color(COLOR_PRIMARY),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(COLOR_PRIMARY),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(COLOR_TEXT_SECONDARY),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(COLOR_PRIMARY),
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        if (!_isPhoneStep)
                          TextField(
                            controller: _otpController,
                            keyboardType: TextInputType.number,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            style: const TextStyle(color: Color(COLOR_TEXT)),
                            maxLength: 6,
                            textAlign: TextAlign.center,
                            decoration: InputDecoration(
                              label: const Text('OTP'),
                              labelStyle: const TextStyle(
                                color: Color(COLOR_TEXT_SECONDARY),
                              ),
                              hintText: '000000',
                              hintStyle: const TextStyle(
                                color: Color(COLOR_TEXT_SECONDARY),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(COLOR_PRIMARY),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(COLOR_TEXT_SECONDARY),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(COLOR_PRIMARY),
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading
                                ? null
                                : _isPhoneStep
                                    ? _handlePhoneSubmit
                                    : _handleOTPVerify,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(COLOR_PRIMARY),
                              disabledBackgroundColor:
                                  const Color(COLOR_PRIMARY).withValues(alpha: 0.5),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Text(
                                    _isPhoneStep
                                        ? 'Send OTP'
                                        : 'Verify & Login',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                        if (!_isPhoneStep)
                          Column(
                            children: [
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _isPhoneStep = true;
                                      _otpController.clear();
                                      _errorMessage = null;
                                    });
                                  },
                                  child: const Text(
                                    'Back',
                                    style: TextStyle(
                                      color: Color(COLOR_PRIMARY),
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(COLOR_WARNING).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(COLOR_WARNING),
                  ),
                ),
                child: const Column(
                  children: [
                    Text(
                      '📱 Demo Mode',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(COLOR_WARNING),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Use any phone number (10+ digits) and OTP: 123456',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(COLOR_TEXT_SECONDARY),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
