import 'package:flutter/material.dart';
import 'app/app.dart';
import 'core/config/app_config.dart';
import 'core/di/injection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Dev flavor configuration
  AppConfig.initialize(
    flavor: AppFlavor.dev,
  );

  // Initialize Core Services (Storage, ApiClient)
  await initDependencies();

  runApp(const CaveXApp());
}
