import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../core/config/app_config.dart';
import '../core/di/injection.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/cart/presentation/cubit/cart_cubit.dart';
import '../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../features/pc_builder/presentation/cubit/builder_cubit.dart';
import 'router/app_router.dart';

class CaveXApp extends StatefulWidget {
  final ThemeMode initialThemeMode;
  final Locale initialLocale;

  const CaveXApp({
    super.key,
    this.initialThemeMode = ThemeMode.dark,
    this.initialLocale = const Locale('en'),
  });

  @override
  State<CaveXApp> createState() => _CaveXAppState();
}

class _CaveXAppState extends State<CaveXApp> {
  late ThemeMode _themeMode;
  late Locale _locale;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.initialThemeMode;
    _locale = widget.initialLocale;
  }

  void setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
  }

  void setLocale(Locale locale) {
    setState(() => _locale = locale);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (_) => sl<AuthCubit>(),
        ),
        BlocProvider<CartCubit>(
          create: (_) => sl<CartCubit>(),
        ),
        BlocProvider<NotificationsCubit>(
          create: (_) => sl<NotificationsCubit>(),
        ),
        BlocProvider<BuilderCubit>(
          create: (_) => sl<BuilderCubit>(),
        ),
      ],
      child: MaterialApp.router(
        title: AppConfig.instance.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: _themeMode,
        locale: _locale,
        supportedLocales: const [
          Locale('en'),
          Locale('ar'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: AppRouter.router,
      ),
    );
  }
}
