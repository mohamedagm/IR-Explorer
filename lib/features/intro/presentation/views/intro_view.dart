import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:ir_explorer/core/theme/app_theme.dart';
import 'package:ir_explorer/features/main_shell/presentation/views/main_shell_view.dart';

class IntroView extends StatefulWidget {
  const IntroView({super.key});

  @override
  State<IntroView> createState() => _IntroViewState();
}

class _IntroViewState extends State<IntroView> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double>    _logoSize;
  late final Animation<double>    _logoY;
  late final Animation<double>    _contentOpacity;
  late final Animation<double>    _contentSlide;

  @override
  void initState() {
    super.initState();
    FlutterNativeSplash.remove();

    _ctrl = AnimationController(vsync: this, duration: 900.ms);

    _logoSize = Tween<double>(begin: 140, end: 90).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );

    // logoY = fraction of half screen height (0 = center, negative = up)
    _logoY = Tween<double>(begin: 0, end: -0.28).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );

    _contentOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.55, 1.0)),
    );

    _contentSlide = Tween<double>(begin: 24, end: 0).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.55, 1.0, curve: Curves.easeOut)),
    );

    // Short pause so the eye registers the native splash position, then animate
    Future.delayed(250.ms, () {
      if (mounted) _ctrl.forward();
    });

    Timer(4.seconds, () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, a, __) => const MainShellView(),
          transitionsBuilder: (_, a, __, child) => FadeTransition(
            opacity: CurveTween(curve: Curves.easeInOut).animate(a),
            child: child,
          ),
          transitionDuration: 800.ms,
        ),
      );
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final halfH = size.height / 2;

    return Scaffold(
      backgroundColor: AppTheme.darkBackgroundColor,
      body: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) {
          final logoSize  = _logoSize.value;
          final centerY   = halfH + (_logoY.value * halfH);
          final logoTop   = centerY - logoSize / 2;
          final logoLeft  = size.width / 2 - logoSize / 2;

          return Stack(
            children: [
              // Logo — starts at screen center (native splash position), moves up
              Positioned(
                top:  logoTop,
                left: logoLeft,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    ui.lerpDouble(24, 18, _ctrl.value)!,
                  ),
                  child: Image.asset(
                    'assets/splash_logo.png',
                    width:  logoSize,
                    height: logoSize,
                    fit:    BoxFit.cover,
                  ),
                ),
              ),

              // Content — fades + slides up from below the logo once it settles
              Positioned(
                top:  logoTop + logoSize + 28,
                left: 0,
                right: 0,
                child: Opacity(
                  opacity: _contentOpacity.value,
                  child: Transform.translate(
                    offset: Offset(0, _contentSlide.value),
                    child: Column(
                      children: [
                        _FocusText(),
                        const SizedBox(height: 10),
                        Text(
                          'SEE BEYOND DATA',
                          style: TextStyle(
                            color:       AppTheme.primaryColor,
                            fontSize:    11,
                            letterSpacing: 4,
                            fontWeight:  FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FocusText extends StatefulWidget {
  @override
  State<_FocusText> createState() => _FocusTextState();
}

class _FocusTextState extends State<_FocusText> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _blur;
  late final Animation<double> _spacing;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: 1000.ms)..forward();
    final curve = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _blur    = Tween<double>(begin: 10, end: 0).animate(curve);
    _spacing = Tween<double>(begin: 24, end: 12).animate(curve);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        final b = _blur.value;
        return ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: b, sigmaY: b),
          child: Text(
            'IRis',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize:      46,
              fontWeight:    FontWeight.w900,
              letterSpacing: _spacing.value,
              color:         Colors.white,
              shadows: const [
                Shadow(color: AppTheme.primaryColor, blurRadius: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}