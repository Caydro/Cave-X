import 'package:flutter/material.dart';
import 'app/app.dart';
import 'core/config/app_config.dart';
import 'core/di/injection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppConfig.initialize(
    flavor: AppFlavor.prod,
  );

  await initDependencies();

  runApp(const CaveXApp(initialThemeMode: ThemeMode.dark));
}
