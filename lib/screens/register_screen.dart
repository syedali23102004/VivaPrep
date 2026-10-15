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

/// Account creation screen styled to match the VivaPrep exam-paper login.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  late final AnimationController _entryController;

  String _selectedRole = 'Student';
  String? _nameError;
  String? _usernameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;
  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  // Validate fields locally before creating the Firebase account.
  Future<void> _submit() async {
    if (_isLoading) return;
    final name = _nameController.text.trim();
    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    final nameError = name.isEmpty
        ? 'Full name is required'
        : name.length < 2
        ? 'Use at least 2 characters'
        : null;
    final usernameError = AuthValidation.username(username);
    final emailError = AuthValidation.email(email);
    final passwordError = password.isEmpty
        ? 'Password is required'
        : password.length < 6
        ? 'Use at least 6 characters'
        : null;
    final confirmPasswordError = confirmPassword.isEmpty
        ? 'Please confirm your password'
        : confirmPassword != password
        ? 'Passwords do not match'
        : null;

    setState(() {
      _nameError = nameError;
      _usernameError = usernameError;
      _emailError = emailError;
      _passwordError = passwordError;
      _confirmPasswordError = confirmPasswordError;
    });
    if ([
      nameError,
      usernameError,
      emailError,
      passwordError,
      confirmPasswordError,
    ].any((error) => error != null)) {
      showAuthMessage(context, 'Check the pink notes and try again.', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = await FirebaseAuthService.instance.register(
        name,
        username,
        email,
        password,
        _selectedRole,
      );
      if (!mounted) return;
      showAuthMessage(context, 'Account created. Welcome to VivaPrep!');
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
      showAuthMessage(context, 'Registration failed: $error', isError: true);
    }
  }

  // Google sign-in uses the shared Firebase service and loading feedback.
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

  // Narrow screens use a centered scrolling sheet; wide screens split the form.
  Widget _buildNarrowLayout(BoxConstraints constraints) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight - 60),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _stagger(_buildBranding(), 0),
                const SizedBox(height: 22),
                _stagger(_buildExamSheet(), 1),
                const SizedBox(height: 20),
                _stagger(_buildLoginLink(), 2),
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
        Expanded(
          child: Container(
            color: AppTheme.indigo,
            alignment: Alignment.center,
            padding: const EdgeInsets.all(36),
            child: _stagger(_buildBranding(onIndigo: true), 0),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, formConstraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: formConstraints.maxHeight - 48,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _stagger(_buildExamSheet(), 0),
                        const SizedBox(height: 18),
                        _stagger(_buildLoginLink(), 1),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _stagger(Widget child, int index) {
    final start = index * 0.16;
    final end = (start + 0.55).clamp(0.0, 1.0);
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

  Widget _buildBranding({bool onIndigo = false}) {
    final foreground = onIndigo ? AppTheme.cream : AppTheme.ink;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppTheme.amber,
                border: Border.all(
                  color: onIndigo
                      ? AppTheme.cream
                      : AppTheme.border(Theme.of(context).brightness),
                  width: AppTheme.borderWidth,
                ),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: onIndigo
                        ? AppTheme.cream
                        : AppTheme.border(Theme.of(context).brightness),
                    offset: AppTheme.shadowOffset,
                    blurRadius: 0,
                  ),
                ],
              ),
              child: const Icon(
                Icons.school_rounded,
                color: AppTheme.ink,
                size: 27,
              ),
            ),
            const SizedBox(width: 13),
            Text(
              'VivaPrep',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: foreground,
                fontSize: 25,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Create your account.\nStart practicing with confidence.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Poppins',
            color: foreground,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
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
          const SizedBox(height: 18),
          Text(
            'Join the viva club.',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 25,
              height: 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          _field(
            label: 'FULL NAME',
            hint: 'Your full name',
            controller: _nameController,
            error: _nameError,
            icon: Icons.person_outline_rounded,
            action: TextInputAction.next,
            onChanged: (_) => _clearError(() => _nameError = null),
          ),
          const SizedBox(height: 13),
          _field(
            label: 'USERNAME',
            hint: 'letters, numbers, and underscores',
            controller: _usernameController,
            error: _usernameError,
            icon: Icons.alternate_email_rounded,
            action: TextInputAction.next,
            onChanged: (_) => _clearError(() => _usernameError = null),
          ),
          const SizedBox(height: 13),
          _field(
            label: 'EMAIL',
            hint: 'you@college.edu',
            controller: _emailController,
            error: _emailError,
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            action: TextInputAction.next,
            onChanged: (_) => _clearError(() => _emailError = null),
          ),
          const SizedBox(height: 13),
          _field(
            label: 'PASSWORD',
            hint: 'At least 6 characters',
            controller: _passwordController,
            error: _passwordError,
            icon: Icons.key_rounded,
            action: TextInputAction.next,
            obscure: !_passwordVisible,
            onChanged: (_) {
              setState(() {
                _passwordError = null;
                if (_confirmPasswordError == 'Passwords do not match') {
                  _confirmPasswordError = null;
                }
              });
            },
            suffixIcon: _visibilityButton(
              visible: _passwordVisible,
              onPressed: () => setState(
                () => _passwordVisible = !_passwordVisible,
              ),
            ),
          ),
          const SizedBox(height: 13),
          _field(
            label: 'CONFIRM PASSWORD',
            hint: 'Enter your password again',
            controller: _confirmPasswordController,
            error: _confirmPasswordError,
            icon: Icons.lock_outline_rounded,
            action: TextInputAction.done,
            obscure: !_confirmPasswordVisible,
            onChanged: (_) =>
                _clearError(() => _confirmPasswordError = null),
            onSubmitted: (_) => _submit(),
            suffixIcon: _visibilityButton(
              visible: _confirmPasswordVisible,
              onPressed: () => setState(
                () => _confirmPasswordVisible = !_confirmPasswordVisible,
              ),
            ),
          ),
          const SizedBox(height: 17),
          RoleToggle(
            selectedRole: _selectedRole,
            onChanged: (role) => setState(() => _selectedRole = role),
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Register',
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
            onPressed: _isLoading ? null : _signInWithGoogle,
          ),
        ],
      ),
    );
  }

  Widget _field({
    required String label,
    required String hint,
    required TextEditingController controller,
    required String? error,
    required IconData icon,
    required ValueChanged<String> onChanged,
    TextInputType? keyboardType,
    TextInputAction? action,
    bool obscure = false,
    Widget? suffixIcon,
    ValueChanged<String>? onSubmitted,
  }) {
    return CustomTextField(
      label: label,
      hintText: hint,
      controller: controller,
      errorText: error,
      prefixIcon: icon,
      keyboardType: keyboardType,
      textInputAction: action,
      obscureText: obscure,
      suffixIcon: suffixIcon,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    );
  }

  Widget _visibilityButton({
    required bool visible,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      tooltip: visible ? 'Hide password' : 'Show password',
      onPressed: onPressed,
      icon: Icon(
        visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        size: 19,
      ),
    );
  }

  void _clearError(VoidCallback clear) {
    setState(clear);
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

  Widget _buildLoginLink() {
    final color = Theme.of(context).colorScheme.onSurface;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Already have an account?',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 5, vertical: 8),
            child: Text(
              'Login',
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
