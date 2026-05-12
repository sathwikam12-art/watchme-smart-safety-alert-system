import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/contact_model.dart';

class SMSService {
  /// Open SMS app with message
  Future<bool> sendSMS({
    required String phoneNumber,
    required String message,
  }) async {
    try {
      final Uri smsUri = Uri.parse(
        "sms:$phoneNumber?body=${Uri.encodeComponent(message)}",
      );

      if (await canLaunchUrl(smsUri)) {
        await launchUrl(smsUri);
        return true;
      } else {
        debugPrint("Cannot open SMS app");
        return false;
      }
    } catch (e) {
      debugPrint("SMS error: $e");
      return false;
    }
  }

  /// Send emergency alert (opens SMS)
  Future<int> sendEmergencyAlert({
    required List<ContactModel> contacts,
    required String googleMapsLink,
  }) async {
    if (contacts.isEmpty) return 0;

    final message = '''
🚨 EMERGENCY ALERT 🚨
I need help!

Location:
$googleMapsLink
''';

    await sendSMS(
      phoneNumber: contacts.first.phone,
      message: message,
    );

    return 1;
  }

  /// Dummy history (to avoid errors)
  Future<List<Map<String, dynamic>>> getAlertHistory() async {
    return [];
  }
}