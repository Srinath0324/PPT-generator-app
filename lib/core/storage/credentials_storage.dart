import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/credentials_model.dart';

class CredentialsStorage {
  static const String _credentialsKey = 'magicslides_credentials';
  
  /// Save user credentials to local storage
  static Future<void> saveCredentials(CredentialsModel credentials) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(credentials.toJson());
    await prefs.setString(_credentialsKey, jsonString);
  }
  
  /// Get stored credentials, returns null if not found
  static Future<CredentialsModel?> getCredentials() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_credentialsKey);
      
      if (jsonString == null) {
        return null;
      }
      
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return CredentialsModel.fromJson(json);
    } catch (e) {
      return null;
    }
  }
  
  /// Clear stored credentials
  static Future<void> clearCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_credentialsKey);
  }
  
  /// Check if credentials are stored
  static Future<bool> hasCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_credentialsKey);
  }
}
