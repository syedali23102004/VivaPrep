import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firebase_auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/auth_helpers.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/role_toggle.dart';
import '../widgets/social_button.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  static const List<String> _questions = [
    'Explain polymorphism?',
    'What is normalization?',
    'Difference between TCP and UDP?',
  ];

  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  late final AnimationController _entryController;
  late final AnimationController _questionController;
  late final List<AnimationController> _floatControllers;

  String _selectedRole = 'Student';
  String? _identifierError;
  String? _passwordError;
  bool _passwordVisible = false;
  bool _rememberMe = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    )..forward();
    _questionController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 13),
    )..repeat();
    _floatControllers = [
      for (final duration in const [
        Duration(milliseconds: 3100),
        Duration(milliseconds: 3700),
        Duration(milliseconds: 3400),
      ])
        AnimationController(vsync: this, duration: duration)
          ..repeat(reverse: true),
    ];
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    _entryController.dispose();
    _questionController.dispose();
    for (final controller in _floatControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading) return;
    final identifier = _identifierController.text.trim();
    final password = _passwordController.text;
    final identifierError = AuthValidation.loginIdentifier(identifier);
    final passwordError = password.isEmpty
        ? 'Password is required'
        : password.length < 6
        ? 'Use at least 6 characters'
        : null;

    setState(() {
      _identifierError = identifierError;
      _passwordError = passwordError;
    });
    if (identifierError != null || passwordError != null) {
      showAuthMessage(context, 'Check the pink notes and try again.', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = await FirebaseAuthService.instance.login(
        identifier,
        password,
      );
      if (!mounted) return;
      showAuthMessage(context, 'Login successful. Welcome to VivaPrep!');
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => HomeScreen(user: user)),
      );
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      showAuthMessage(context, error.message, isError: true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      showAuthMessage(
        context,
        'Login failed: $error',
        isError: true,
      );
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      final user = await FirebaseAuthService.instance.signInWithGoogle();
      if (!mounted) return;
      showAuthMessage(context, 'Signed in with Google.');
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => HomeScreen(user: user)),
      );
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      showAuthMessage(context, error.message, isError: true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      showAuthMessage(context, 'Google sign-in failed: $error', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final brightness = Theme.of(context).brightness;
            return Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(painter: PaperRulePainter(brightness)),
                if (constraints.maxWidth > 900)
                  _buildWideLayout(constraints)
                else
                  _buildNarrowLayout(constraints),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildNarrowLayout(BoxConstraints constraints) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 36),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight - 54),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _stagger(_buildCompactHero(), 0),
                const SizedBox(height: 23),
                _stagger(_buildExamSheet(), 1),
                const SizedBox(height: 22),
                _stagger(_buildSignUp(), 2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWideLayout(BoxConstraints constraints) {
    return Row(
      children: [
        Expanded(child: _buildHeroPanel()),
        Expanded(
          child: LayoutBuilder(
            builder: (context, rightConstraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 28,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: rightConstraints.maxHeight - 56,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _stagger(_buildExamSheet(), 0),
                          const SizedBox(height: 20),
                          _stagger(_buildSignUp(), 1),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _stagger(Widget child, int index) {
    final start = (index * 0.15).clamp(0.0, 0.6);
    final end = (start + 0.42).clamp(0.0, 1.0);
    final animation = CurvedAnimation(
      parent: _entryController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.1),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  Widget _buildCompactHero() {
    return Column(
      children: [
        _buildWordmark(),
        const SizedBox(height: 9),
        const Text(
          'Practice Smart. Face Your Viva with Confidence.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Poppins',
            color: AppTheme.ink,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 18),
        _buildCyclingSticker(),
      ],
    );
  }

  Widget _buildWordmark({bool onIndigo = false}) {
    final borderColor = onIndigo
        ? AppTheme.cream
        : AppTheme.border(Theme.of(context).brightness);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Transform.rotate(
          angle: -6 * math.pi / 180,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.indigo,
              border: Border.all(
                color: borderColor,
                width: AppTheme.borderWidth,
              ),
              borderRadius: BorderRadius.circular(9),
              boxShadow: [
                BoxShadow(
                  color: borderColor,
                  offset: AppTheme.shadowOffset,
                  blurRadius: 0,
                ),
              ],
            ),
            child: const Icon(
              Icons.school_rounded,
              color: AppTheme.cream,
              size: 26,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Text(
          'VivaPrep',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: onIndigo ? AppTheme.cream : AppTheme.ink,
            fontSize: 23,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildCyclingSticker() {
    return AnimatedBuilder(
      animation: _questionController,
      builder: (context, child) {
        final sequence = _questionController.value * _questions.length;
        final questionIndex = sequence.floor() % _questions.length;
        final phase = sequence - sequence.floor();
        final progress = phase < 0.62
            ? phase / 0.62
            : phase < 0.8
            ? 1.0
            : (1 - (phase - 0.8) / 0.2).clamp(0.0, 1.0);
        final text = _questions[questionIndex];
        final characterCount = (text.length * progress).floor();
        return Transform.rotate(
          angle: -2 * math.pi / 180,
          child: _sticker(
            color: AppTheme.amber,
            width: 278,
            question: '${text.substring(0, characterCount)}▍',
            eyebrow: 'QUICK QUESTION  /  ${questionIndex + 1}',
          ),
        );
      },
    );
  }

  Widget _buildHeroPanel() {
    return Container(
      color: AppTheme.indigo,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _IndigoDoodlePainter())),
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(38, 32, 34, 34),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 660),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _stagger(_buildWordmark(onIndigo: true), 0),
                  const SizedBox(height: 46),
                  _stagger(
                    const Text(
                      'Practice.\nFail safe.\nAce the viva.',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: AppTheme.cream,
                        fontSize: 42,
                        height: 1.05,
                        letterSpacing: -1.6,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    1,
                  ),
                  const SizedBox(height: 35),
                  for (var index = 0; index < _questions.length; index++) ...[
                    _stagger(
                      Align(
                        alignment: index.isEven
                            ? Alignment.centerLeft
                            : Alignment.centerRight,
                        child: _buildFloatingSticker(index),
                      ),
                      2,
                    ),
                    if (index < _questions.length - 1)
                      const SizedBox(height: 14),
                  ],
                  const SizedBox(height: 27),
                  _stagger(_buildHeroBadges(), 3),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingSticker(int index) {
    const rotations = [-4.0, 2.5, 5.0];
    const colors = [AppTheme.cream, AppTheme.teal, AppTheme.amber];
    return AnimatedBuilder(
      animation: _floatControllers[index],
      builder: (context, child) {
        final y = math.sin(_floatControllers[index].value * math.pi * 2) * 5;
        return Transform.translate(
          offset: Offset(0, y),
          child: Transform.rotate(
            angle: rotations[index] * math.pi / 180,
            child: child,
          ),
        );
      },
      child: _sticker(
        question: _questions[index],
        color: colors[index],
        width: 220,
        eyebrow: 'VIVA CARD  /  0${index + 1}',
      ),
    );
  }

  Widget _sticker({
    required String question,
    required Color color,
    required double width,
    required String eyebrow,
  }) {
    final brightness = Theme.of(context).brightness;
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(
          color: AppTheme.border(brightness),
          width: AppTheme.borderWidth,
        ),
        borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
        boxShadow: [AppTheme.hardShadow(brightness)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow,
            style: const TextStyle(
              fontFamily: 'Poppins',
              color: AppTheme.ink,
              fontSize: 8,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            question,
            style: const TextStyle(
              fontFamily: 'Poppins',
              color: AppTheme.ink,
              fontSize: 12,
              height: 1.25,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBadges() {
    return Wrap(
      spacing: 14,
      runSpacing: 13,
      children: [
        _badge('Weak topics: 3', AppTheme.amber),
        Transform.rotate(
          angle: 3 * math.pi / 180,
          child: _badge('Random Viva Mode  ↗', AppTheme.pink),
        ),
      ],
    );
  }

  Widget _badge(String label, Color fill) {
    final borderColor = AppTheme.border(Theme.of(context).brightness);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: fill,
        border: Border.all(color: borderColor, width: AppTheme.borderWidth),
        borderRadius: BorderRadius.circular(11),
        boxShadow: [
          BoxShadow(
            color: borderColor,
            offset: AppTheme.shadowOffset,
            blurRadius: 0,
          ),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Poppins',
          color: AppTheme.ink,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildExamSheet() {
    final brightness = Theme.of(context).brightness;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
      decoration: BoxDecoration(
        color: AppTheme.surface(brightness),
        border: Border.all(
          color: AppTheme.border(brightness),
          width: AppTheme.borderWidth,
        ),
        borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
        boxShadow: [AppTheme.hardShadow(brightness)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildPaperHeader(brightness),
          const SizedBox(height: 20),
          _buildHeadline(),
          const SizedBox(height: 20),
          RoleToggle(
            selectedRole: _selectedRole,
            onChanged: (role) => setState(() => _selectedRole = role),
          ),
          const SizedBox(height: 17),
          CustomTextField(
            label: 'USERNAME OR EMAIL',
            hintText: 'username or you@college.edu',
            controller: _identifierController,
            onChanged: (_) {
              if (_identifierError != null) {
                setState(() => _identifierError = null);
              }
            },
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            prefixIcon: Icons.alternate_email_rounded,
            errorText: _identifierError,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'PASSWORD',
            hintText: 'At least 6 characters',
            controller: _passwordController,
            onChanged: (_) {
              if (_passwordError != null) {
                setState(() => _passwordError = null);
              }
            },
            obscureText: !_passwordVisible,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            prefixIcon: Icons.key_rounded,
            errorText: _passwordError,
            suffixIcon: IconButton(
              tooltip: _passwordVisible ? 'Hide password' : 'Show password',
              onPressed: () => setState(() {
                _passwordVisible = !_passwordVisible;
              }),
              icon: Icon(
                _passwordVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 19,
              ),
            ),
          ),
          const SizedBox(height: 13),
          _buildRememberAndForgot(brightness),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Login',
            onPressed: _isLoading ? null : _submit,
            isLoading: _isLoading,
          ),
          const SizedBox(height: 18),
          _buildDivider(brightness),
          const SizedBox(height: 15),
          SocialButton(
            label: 'Continue with Google',
            icon: const Text(
              'G',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Color(0xFF4285F4),
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: _isLoading
                ? null
                : _signInWithGoogle,
          ),
        ],
      ),
    );
  }

  Widget _buildPaperHeader(Brightness brightness) {
    final color = AppTheme.border(brightness);
    return Column(
      children: [
        Row(
          children: [
            Text(
              'NAME',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: color,
                fontSize: 8,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(child: Container(height: 1.2, color: color)),
            const SizedBox(width: 14),
            Text(
              'ROLL NO.',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: color,
                fontSize: 8,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(width: 6),
            SizedBox(width: 46, child: Container(height: 1.2, color: color)),
          ],
        ),
        const SizedBox(height: 10),
        Container(height: 1, color: color.withValues(alpha: 0.3)),
      ],
    );
  }

  Widget _buildHeadline() {
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'Ready for your '),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              color: AppTheme.amber,
              child: const Text(
                'viva',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppTheme.ink,
                  fontSize: 32,
                  height: 1.1,
                  letterSpacing: -1.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const TextSpan(text: '?'),
        ],
        style: const TextStyle(
          fontFamily: 'Poppins',
          color: AppTheme.ink,
          fontSize: 32,
          height: 1.1,
          letterSpacing: -1.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildRememberAndForgot(Brightness brightness) {
    final borderColor = AppTheme.border(brightness);
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: _isLoading
                ? null
                : () => setState(() => _rememberMe = !_rememberMe),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 130),
                  width: 23,
                  height: 23,
                  decoration: BoxDecoration(
                    color: _rememberMe
                        ? AppTheme.teal
                        : AppTheme.surface(brightness),
                    border: Border.all(
                      color: borderColor,
                      width: AppTheme.borderWidth,
                    ),
                    borderRadius: BorderRadius.circular(5),
                    boxShadow: [
                      BoxShadow(
                        color: borderColor,
                        offset: const Offset(2, 2),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: _rememberMe
                      ? Icon(Icons.check_rounded, size: 17, color: AppTheme.ink)
                      : null,
                ),
                const SizedBox(width: 9),
                Flexible(
                  child: Text(
                    'Remember me',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        TextButton(
          onPressed: _isLoading
              ? null
              : () => showAuthMessage(
                  context,
                  'Password recovery is not available yet.',
                ),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.onSurface,
            padding: const EdgeInsets.symmetric(horizontal: 2),
            minimumSize: const Size(0, 38),
            textStyle: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
              decorationThickness: 1.5,
            ),
          ),
          child: const Text('Forgot password?'),
        ),
      ],
    );
  }

  Widget _buildDivider(Brightness brightness) {
    final color = AppTheme.border(brightness);
    return Row(
      children: [
        Expanded(child: Container(height: 1.5, color: color)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'or',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(child: Container(height: 1.5, color: color)),
      ],
    );
  }

  Widget _buildSignUp() {
    final color = Theme.of(context).colorScheme.onSurface;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          "Don't have an account?",
          style: TextStyle(
            fontFamily: 'Poppins',
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const RegisterScreen(),
              ),
            );
          },
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 5, vertical: 8),
            child: Text(
              'Sign Up',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppTheme.indigo,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
                decorationThickness: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _IndigoDoodlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.cream.withValues(alpha: 0.09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    for (var index = 0; index < 5; index++) {
      final path = Path()
        ..moveTo(size.width * (0.72 + index * 0.045), -24)
        ..cubicTo(
          size.width * (0.47 + index * 0.04),
          size.height * 0.25,
          size.width * (0.98 - index * 0.025),
          size.height * 0.52,
          size.width * (0.72 + index * 0.035),
          size.height + 25,
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
