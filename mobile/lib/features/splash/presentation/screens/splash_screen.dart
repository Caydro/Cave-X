import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../notifications/presentation/cubit/notifications_cubit.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _spinController;
  late final AnimationController _pulseController;
  late final AnimationController _progressController;

  late final Animation<double> _pulseAnimation;
  late final Animation<double> _progressAnimation;

  final List<String> _statusMessages = [
    'INITIALIZING NEURAL HARDWARE BUS...',
    'SYNCING BENCHMARK SPEC ENGINE...',
    'CHECKING RIG COMPATIBILITY MATRIX...',
    'SYSTEM ONLINE // CAVE X READY',
  ];
  int _currentStatusIndex = 0;

  @override
  void initState() {
    super.initState();

    // 1. Continuous futuristic rotation for outer/inner tech rings
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    // 2. Breathing / pulsing animation for central logo
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOutSine),
    );

    // 3. Smooth progress bar loading from 0 to 100%
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOutCubic),
    );

    _progressController.addListener(() {
      final progress = _progressController.value;
      final step = (progress * (_statusMessages.length - 1)).floor();
      if (step != _currentStatusIndex && step < _statusMessages.length) {
        setState(() => _currentStatusIndex = step);
      }
    });

    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigateToHome();
      }
    });

    // Start loading sequence
    _progressController.forward();
    context.read<AuthCubit>().checkAuthStatus();
    context.read<CartCubit>().loadCart();
    context.read<NotificationsCubit>().fetchNotifications();
  }

  void _navigateToHome() {
    if (!mounted) return;
    context.go('/');
  }

  @override
  void dispose() {
    _spinController.dispose();
    _pulseController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090B0E),
      body: Stack(
        children: [
          // Ambient Cyber Radial Glows in background
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primaryCyan.withAlpha(35),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            right: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF00E676).withAlpha(30),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Central Animated Composition
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Rotating Neon Rings + Glowing Logo Centerpiece
                      SizedBox(
                        width: 260,
                        height: 260,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Outer rotating dashed cyan neon ring
                            AnimatedBuilder(
                              animation: _spinController,
                              builder: (context, child) {
                                return Transform.rotate(
                                  angle: _spinController.value * 2 * math.pi,
                                  child: CustomPaint(
                                    size: const Size(250, 250),
                                    painter: _TechOrbitRingPainter(
                                      color: AppColors.primaryCyan,
                                      dashed: true,
                                      strokeWidth: 2.2,
                                    ),
                                  ),
                                );
                              },
                            ),

                            // Inner counter-rotating emerald tech ring
                            AnimatedBuilder(
                              animation: _spinController,
                              builder: (context, child) {
                                return Transform.rotate(
                                  angle: -_spinController.value * 2 * math.pi * 0.7,
                                  child: CustomPaint(
                                    size: const Size(220, 220),
                                    painter: _TechOrbitRingPainter(
                                      color: const Color(0xFF00E676),
                                      dashed: false,
                                      strokeWidth: 1.6,
                                    ),
                                  ),
                                );
                              },
                            ),

                            // Central Pulsing Breathing Cave X Logo
                            ScaleTransition(
                              scale: _pulseAnimation,
                              child: Container(
                                width: 175,
                                height: 175,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primaryCyan.withAlpha(80),
                                      blurRadius: 36,
                                      spreadRadius: 4,
                                    ),
                                    BoxShadow(
                                      color: const Color(0xFF00E676).withAlpha(50),
                                      blurRadius: 48,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: Image.asset(
                                    'assets/images/cave_x_logo.png',
                                    fit: BoxFit.cover,
                                    width: 175,
                                    height: 175,
                                    cacheWidth: 350,
                                    cacheHeight: 350,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 48),

                      // Brand Label & Precision Tag
                      const Text(
                        'CAVE X',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 4.0,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'HIGH PERFORMANCE HARDWARE & PC BUILDS',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.8,
                          color: AppColors.primaryCyan.withAlpha(220),
                        ),
                      ),

                      const SizedBox(height: 36),

                      // Futuristic Progress Bar
                      AnimatedBuilder(
                        animation: _progressAnimation,
                        builder: (context, child) {
                          final value = _progressAnimation.value;
                          final percentage = (value * 100).toInt();

                          return Column(
                            children: [
                              Container(
                                height: 6,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF161A22),
                                  borderRadius: BorderRadius.circular(3),
                                  border: Border.all(
                                    color: AppColors.borderSubtle.withAlpha(60),
                                    width: 1,
                                  ),
                                ),
                                child: FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: value.clamp(0.01, 1.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(3),
                                      gradient: const LinearGradient(
                                        colors: [
                                          AppColors.primaryCyan,
                                          Color(0xFF00E676),
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.primaryCyan.withAlpha(150),
                                          blurRadius: 8,
                                          spreadRadius: 1,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      _statusMessages[_currentStatusIndex],
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'monospace',
                                        letterSpacing: 0.8,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '$percentage%',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      fontFamily: 'monospace',
                                      color: AppColors.primaryCyan,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 28),

                      // Tap to Skip hint (for instant access)
                      GestureDetector(
                        onTap: _navigateToHome,
                        child: Text(
                          'TAP TO ENTER',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5,
                            color: AppColors.textSecondary.withAlpha(120),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom Tech Orbit Ring Painter for high-tech concentric neon rings
class _TechOrbitRingPainter extends CustomPainter {
  final Color color;
  final bool dashed;
  final double strokeWidth;

  _TechOrbitRingPainter({
    required this.color,
    required this.dashed,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paint = Paint()
      ..color = color.withAlpha(dashed ? 160 : 100)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    if (!dashed) {
      canvas.drawCircle(center, radius, paint);
      // Small sensor notches
      final notchPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;
      for (int i = 0; i < 4; i++) {
        final angle = i * math.pi / 2;
        final x = center.dx + radius * math.cos(angle);
        final y = center.dy + radius * math.sin(angle);
        canvas.drawCircle(Offset(x, y), 2.5, notchPaint);
      }
    } else {
      const segmentCount = 18;
      const sweepAngle = (2 * math.pi) / segmentCount;
      for (int i = 0; i < segmentCount; i++) {
        if (i % 2 == 0) {
          final startAngle = i * sweepAngle;
          canvas.drawArc(
            Rect.fromCircle(center: center, radius: radius),
            startAngle,
            sweepAngle * 0.65,
            false,
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TechOrbitRingPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.dashed != dashed;
}
