
import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String customUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: '',
  );

  static String get baseUrl {
    if (customUrl.isNotEmpty) {
      return customUrl;
    }

    if (kIsWeb) {
      return 'http://localhost/kostmanager_api/api';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2/kostmanager_api/api';
    }

    return 'http://localhost/kostmanager_api/api';
  }
}
