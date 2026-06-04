import 'package:flutter/foundation.dart';

class ApiConstants {
  // Use 10.0.2.2 for Android emulator to connect to localhost, 127.0.0.1 for web/desktop
  static const String baseUrl = kIsWeb ? "http://127.0.0.1:8000" : "http://10.0.2.2:8000"; 
  static const String recommendEndpoint = "/api/v1/recommend";
  static const String planEndpoint      = "/api/v1/plan";
  static const String searchEndpoint    = "/api/v1/search";
}