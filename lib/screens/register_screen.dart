import 'dart:async';

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firebase_auth_service.dart';
import '../utils/auth_helpers.dart';
import '../widgets/auth_screen_shell.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/social_button.dart';
import 'login_screen.dart';

enum _UsernameStatus { idle, invalid, checking, available, taken }

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  Timer? _usernameDebounce;

  _UsernameStatus _usernameStatus = _UsernameStatus.idle;
  String? _usernameStatusMessage;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;
  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;
  bool _isLoading = false;

  bool get _canRegister {
    final name = _nameController.text.trim();
    return !_isLoading &&
        _usernameStatus == _UsernameStatus.available &&
        name.length >= 2 &&
        AuthValidation.username(_usernameController.text) == null &&
        AuthValidation.email(_emailController.text) == null &&
        _passwordRules.every((satisfied) => satisfied) &&
        _confirmPasswordController.text == _passwordController.text;
  }

  List<bool> get _passwordRules {
    return AuthValidation.passwordRules(_passwordController.text);
  }

  @override
  void dispose() {
    _usernameDebounce?.cancel();
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onUsernameChanged(String value) {
    _usernameDebounce?.cancel();
    final validationError = AuthValidation.username(value);
    setState(() {
      _usernameStatusMessage = validationError;
      _usernameStatus = value.trim().isEmpty
          ? _UsernameStatus.idle
          : validationError != null
          ? _UsernameStatus.invalid
          : _UsernameStatus.checking;
    });
    if (validationError != null || value.trim().isEmpty) return;

    final username = value.trim();
    final normalized = username.toLowerCase();
    _usernameDebounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        final available = await FirebaseAuthService.instance
            .isUsernameAvailable(username);
        if (!mounted) return;
        if (_usernameController.text.trim().toLowerCase() != normalized) {
          return;
        }
        setState(() {
          _usernameStatus = available
              ? _UsernameStatus.available
              : _UsernameStatus.taken;
          _usernameStatusMessage = available
              ? 'Username available'
              : 'Username already taken';
        });
      } on AuthException catch (error) {
        if (!mounted) return;
        if (_usernameController.text.trim().toLowerCase() != normalized) {
          return;
        }
        setState(() {
          _usernameStatus = _UsernameStatus.invalid;
          _usernameStatusMessage = error.message;
        });
      } catch (error) {
        if (!mounted) return;
        if (_usernameController.text.trim().toLowerCase() != normalized) {
          return;
        }
        setState(() {
          _usernameStatus = _UsernameStatus.invalid;
          _usernameStatusMessage =
              'Could not check username. Please try again.';
        });
        debugPrint('Username availability check failed: $error');
      }
    });
  }

  Widget _passwordGuidance() {
    final colors = Theme.of(context).colorScheme;
    final rules = _passwordRules;
    final strength = rules.where((satisfied) => satisfied).length;
    final strengthLabel = strength <= 2
        ? 'Weak'
        : strength <= 4
        ? 'Medium'
        : 'Strong';
    final strengthColor = strength <= 2
        ? colors.error
        : strength <= 4
        ? const Color(0xFFE58A16)
        : const Color(0xFF16834B);
    const ruleLabels = [
      'At least 8 characters',
      'At least one uppercase letter (A-Z)',
      'At least one lowercase letter (a-z)',
      'At least one number (0-9)',
      'At least one special character',
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: strength / rules.length,
                    minHeight: 5,
                    color: strengthColor,
                    backgroundColor: colors.outlineVariant,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                strengthLabel,
                style: TextStyle(
                  color: strengthColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (var index = 0; index < rules.length; index++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Icon(
                    rules[index]
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: rules[index]
                        ? const Color(0xFF16834B)
                        : colors.onSurfaceVariant,
                    size: 14,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    ruleLabels[index],
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: rules[index]
                          ? const Color(0xFF16834B)
                          : colors.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _passwordMatchLine() {
    final confirmation = _confirmPasswordController.text;
    if (confirmation.isEmpty) return const SizedBox.shrink();
    final matches = confirmation == _passwordController.text;
    final color = matches
        ? const Color(0xFF16834B)
        : Theme.of(context).colorScheme.error;
    return Padding(
      padding: const EdgeInsets.only(top: 7, left: 3),
      child: Row(
        children: [
          Icon(
            matches
                ? Icons.check_circle_outline_rounded
                : Icons.cancel_outlined,
            size: 15,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            matches ? 'Passwords match' : 'Passwords do not match',
            style: TextStyle(color: color, fontSize: 11, height: 1.3),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (!_canRegister) return;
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
    final passwordError = _passwordRules.every((satisfied) => satisfied)
        ? null
        : 'Meet all password requirements';
    final confirmPasswordError = confirmPassword.isEmpty
        ? 'Please confirm your password'
        : confirmPassword != password
        ? 'Passwords do not match'
        : null;

    setState(() {
      _nameError = nameError;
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
      showAuthMessage(
        context,
        'Check the highlighted fields and try again.',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await FirebaseAuthService.instance.register(
        name,
        username,
        email,
        password,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        if (error.message == 'That username is already taken.') {
          _usernameStatus = _UsernameStatus.taken;
          _usernameStatusMessage = 'Username already taken';
        }
      });
      showAuthMessage(context, error.message, isError: true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      showAuthMessage(context, 'Registration failed: $error', isError: true);
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      await FirebaseAuthService.instance.signInWithGoogle();
      if (!mounted) return;
      Navigator.of(context).pop();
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

  Widget _usernameStatusLine() {
    final colorScheme = Theme.of(context).colorScheme;
    final (message, color, icon) = switch (_usernameStatus) {
      _UsernameStatus.idle => ('', colorScheme.onSurfaceVariant, null),
      _UsernameStatus.invalid => (
        _usernameStatusMessage ?? '',
        colorScheme.error,
        Icons.error_outline_rounded,
      ),
      _UsernameStatus.checking => (
        'Checking...',
        colorScheme.onSurfaceVariant,
        null,
      ),
      _UsernameStatus.available => (
        'Username available',
        const Color(0xFF16834B),
        Icons.check_circle_outline_rounded,
      ),
      _UsernameStatus.taken => (
        'Username already taken',
        colorScheme.error,
        Icons.cancel_outlined,
      ),
    };
    if (_usernameStatus == _UsernameStatus.idle) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 7, left: 3),
      child: Row(
        children: [
          if (_usernameStatus == _UsernameStatus.checking)
            SizedBox.square(
              dimension: 13,
              child: CircularProgressIndicator(strokeWidth: 1.8, color: color),
            )
          else if (icon != null)
            Icon(icon, size: 15, color: color),
          if (_usernameStatus == _UsernameStatus.checking || icon != null)
            const SizedBox(width: 6),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: color, fontSize: 11, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScreenShell(
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Create your account',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontSize: 34,
              fontWeight: FontWeight.w300,
              letterSpacing: -0.9,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Start practicing with confidence.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 22),
          CustomTextField(
            label: 'Full name',
            hintText: 'Your full name',
            controller: _nameController,
            errorText: _nameError,
            prefixIcon: Icons.person_outline_rounded,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              setState(() => _nameError = null);
            },
          ),
          const SizedBox(height: 14),
          CustomTextField(
            label: 'Username',
            hintText: '3-20 letters, numbers, or underscores',
            controller: _usernameController,
            prefixIcon: Icons.alternate_email_rounded,
            textInputAction: TextInputAction.next,
            onChanged: _onUsernameChanged,
          ),
          _usernameStatusLine(),
          const SizedBox(height: 14),
          CustomTextField(
            label: 'Email',
            hintText: 'you@college.edu',
            controller: _emailController,
            errorText: _emailError,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            prefixIcon: Icons.mail_outline_rounded,
            onChanged: (_) {
              setState(() => _emailError = null);
            },
          ),
          const SizedBox(height: 14),
          CustomTextField(
            label: 'Password',
            hintText: 'Create a strong password',
            controller: _passwordController,
            errorText: _passwordError,
            obscureText: !_passwordVisible,
            textInputAction: TextInputAction.next,
            prefixIcon: Icons.lock_outline_rounded,
            onChanged: (_) {
              setState(() {
                _passwordError = null;
                _confirmPasswordError = null;
              });
            },
            suffixIcon: IconButton(
              tooltip: _passwordVisible ? 'Hide password' : 'Show password',
              onPressed: () =>
                  setState(() => _passwordVisible = !_passwordVisible),
              icon: Icon(
                _passwordVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
              ),
            ),
          ),
          _passwordGuidance(),
          const SizedBox(height: 14),
          CustomTextField(
            label: 'Confirm password',
            hintText: 'Enter your password again',
            controller: _confirmPasswordController,
            errorText: _confirmPasswordError,
            obscureText: !_confirmPasswordVisible,
            textInputAction: TextInputAction.done,
            prefixIcon: Icons.lock_outline_rounded,
            onChanged: (_) => setState(() => _confirmPasswordError = null),
            onSubmitted: (_) => _submit(),
            suffixIcon: IconButton(
              tooltip: _confirmPasswordVisible
                  ? 'Hide password'
                  : 'Show password',
              onPressed: () => setState(
                () => _confirmPasswordVisible = !_confirmPasswordVisible,
              ),
              icon: Icon(
                _confirmPasswordVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
              ),
            ),
          ),
          _passwordMatchLine(),
          const SizedBox(height: 17),
          PrimaryButton(
            label: 'Create Account',
            onPressed: _canRegister ? _submit : null,
            isLoading: _isLoading,
          ),
          const SizedBox(height: 17),
          const _OrDivider(),
          const SizedBox(height: 15),
          SocialButton(
            label: 'Continue with Google',
            icon: const Text(
              'G',
              style: TextStyle(
                color: Color(0xFF4285F4),
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: _isLoading ? null : _signInWithGoogle,
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Already have an account? '),
              TextButton(
                onPressed: _isLoading
                    ? null
                    : () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => const LoginScreen(),
                        ),
                      ),
                child: const Text('Login'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.outlineVariant;
    return Row(
      children: [
        Expanded(child: Divider(color: color)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'or',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(child: Divider(color: color)),
      ],
    );
  }
}
