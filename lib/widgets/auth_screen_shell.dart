import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AuthScreenShell extends StatefulWidget {
  const AuthScreenShell({super.key, required this.form});

  final Widget form;

  @override
  State<AuthScreenShell> createState() => _AuthScreenShellState();
}

class _AuthScreenShellState extends State<AuthScreenShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  Widget _enter(Widget child, double start) {
    final animation = CurvedAnimation(
      parent: _entryController,
      curve: Interval(start, 1, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.025),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  Widget _brand(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.62),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
          ),
          child: const Icon(
            Icons.school_rounded,
            color: AppColors.ink,
            size: 23,
          ),
        ),
        const SizedBox(width: 11),
        Text(
          'VivaPrep',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.ink,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth > 600;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 28 : 20,
                vertical: wide ? 28 : 18,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - (wide ? 56 : 36),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _enter(_AuthHero(brand: _brand(context)), 0),
                        const SizedBox(height: 27),
                        _enter(widget.form, 0.12),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AuthHero extends StatelessWidget {
  const _AuthHero({required this.brand});

  final Widget brand;

  @override
  Widget build(BuildContext context) => Container(
    height: 218,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.primary, AppColors.sky],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Stack(
      children: [
        Positioned(
          right: -28,
          top: 26,
          child: _GlassShape(
            width: 164,
            height: 142,
            rotation: -0.25,
            color: Colors.white,
          ),
        ),
        Positioned(
          right: 88,
          top: 78,
          child: _GlassShape(
            width: 86,
            height: 76,
            rotation: 0.45,
            color: AppColors.lavenderLight,
          ),
        ),
        Positioned(left: 22, top: 22, child: brand),
        Positioned(
          left: 24,
          bottom: 20,
          child: Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 17,
                color: AppColors.ink.withValues(alpha: 0.65),
              ),
              const SizedBox(width: 7),
              Text(
                'Practice today. Shine tomorrow.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.ink.withValues(alpha: 0.72),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _GlassShape extends StatelessWidget {
  const _GlassShape({
    required this.width,
    required this.height,
    required this.rotation,
    required this.color,
  });

  final double width;
  final double height;
  final double rotation;
  final Color color;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: rotation,
    child: Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.24),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: Colors.white.withValues(alpha: 0.65)),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.28),
            blurRadius: 28,
            spreadRadius: 2,
          ),
        ],
      ),
    ),
  );
}
