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
            AppFlavor.dev => 'http://10.0.2.2:8000/api/v1', // Android emulator default to Laragon
            AppFlavor.staging => 'https://staging-api.cavex.store/api/v1',
            AppFlavor.prod => 'https://api.cavex.store/api/v1',
          },
    );
  }

  bool get isDev => flavor == AppFlavor.dev;
  bool get isProd => flavor == AppFlavor.prod;
}
