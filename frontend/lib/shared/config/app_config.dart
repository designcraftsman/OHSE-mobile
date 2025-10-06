import 'dart:io';
import 'package:flutter/foundation.dart';

class AppConfig {
  // Determine the base URL based on the platform
  static String get apiBaseUrl {
    if (kIsWeb) {
      // For web (Docker deployment with Nginx proxy), use relative paths
      return '/api/v1/';
    } else if (Platform.isAndroid) {
      // For Android emulator, use 10.0.2.2 which maps to host localhost
      return 'http://10.0.2.2:8081/api/v1/';
    } else if (Platform.isIOS) {
      // For iOS simulator, use localhost
      return 'http://localhost:8081/api/v1/';
    } else {
      // For other platforms (Windows, macOS, Linux), use localhost
      return 'http://localhost:8081/api/v1/';
    }
  }

  static String get apiUrl => apiBaseUrl;

  static String get keycloakBaseUrl {
    if (kIsWeb) {
      // For web (Docker deployment with Nginx proxy), use relative paths
      return '/auth';
    } else if (Platform.isAndroid) {
      // For Android emulator, use 10.0.2.2 which maps to host localhost
      return 'http://10.0.2.2:8080/auth';
    } else if (Platform.isIOS) {
      // For iOS simulator, use localhost
      return 'http://localhost:8080/auth';
    } else {
      // For other platforms (Windows, macOS, Linux), use localhost
      return 'http://localhost:8080/auth';
    }
  }

  static String get keycloakUrl => '$keycloakBaseUrl/realms/oshapp';
  static String get keycloakDiscoveryUrl =>
      '$keycloakUrl/.well-known/openid-configuration';
}
