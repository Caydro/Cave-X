import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

enum AppFlavor { dev, staging, prod }

class AppConfig {
  final AppFlavor flavor;
  final String appName;
  final String apiBaseUrl;

  const AppConfig({
    required this.flavor,
    required this.appName,
    required this.apiBaseUrl,
  });

  static late final AppConfig instance;

  static String _defaultDevBaseUrl() {
    if (kIsWeb) return 'http://127.0.0.1:8000/api/v1';
    try {
      if (Platform.isAndroid) return 'http://10.0.2.2:8000/api/v1';
    } catch (_) {}
    return 'http://127.0.0.1:8000/api/v1';
  }

  static void initialize({
    required AppFlavor flavor,
    String? apiBaseUrl,
  }) {
    instance = AppConfig(
      flavor: flavor,
      appName: switch (flavor) {
        AppFlavor.dev => 'Cave X (Dev)',
        AppFlavor.staging => 'Cave X (Staging)',
        AppFlavor.prod => 'Cave X',
      },
      apiBaseUrl: apiBaseUrl ??
          switch (flavor) {
            AppFlavor.dev => _defaultDevBaseUrl(),
            AppFlavor.staging => 'https://staging-api.cavex.store/api/v1',
            AppFlavor.prod => 'https://api.cavex.store/api/v1',
          },
    );
  }

  bool get isDev => flavor == AppFlavor.dev;
  bool get isProd => flavor == AppFlavor.prod;
}
