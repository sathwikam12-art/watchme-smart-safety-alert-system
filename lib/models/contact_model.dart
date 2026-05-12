import 'dart:convert';

/// Model representing an emergency contact
/// Contains name and phone number for SMS alerts
class ContactModel {
  final String name;
  final String phone;

  ContactModel({
    required this.name,
    required this.phone,
  });

  /// Convert ContactModel to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
    };
  }

  /// Create ContactModel from JSON
  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
    );
  }

  /// Convert ContactModel to JSON string
  String toJsonString() {
    return jsonEncode(toJson());
  }

  /// Create ContactModel from JSON string
  factory ContactModel.fromJsonString(String jsonString) {
    return ContactModel.fromJson(jsonDecode(jsonString));
  }

  @override
  String toString() => 'ContactModel(name: $name, phone: $phone)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContactModel &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          phone == other.phone;

  @override
  int get hashCode => name.hashCode ^ phone.hashCode;
}
