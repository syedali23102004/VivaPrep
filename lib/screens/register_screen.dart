import 'dart:async';

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firebase_auth_service.dart';
import '../utils/auth_helpers.dart';
import '../widgets/auth_screen_shell.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/role_toggle.dart';
import '../widgets/social_button.dart';
import 'home_screen.dart';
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

  String _selectedRole = 'Student';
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
    final password = _passwordController.text;
    return !_isLoading &&
        _usernameStatus == _UsernameStatus.available &&
        name.length >= 2 &&
        AuthValidation.username(_usernameController.text) == null &&
        AuthValidation.email(_emailController.text) == null &&
        password.length >= 6 &&
        _confirmPasswordController.text == password;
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
              ? 'Username is available'
              : 'Username is already taken';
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

  void _clearFieldError(VoidCallback clear) {
    setState(clear);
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
        'Username is available',
        const Color(0xFF16834B),
        Icons.check_circle_outline_rounded,
      ),
      _UsernameStatus.taken => (
        'Username is already taken',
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
            style: Theme.of(context).textTheme.headlineSmall,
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
            hintText: 'Letters, numbers, and underscores',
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
            hintText: 'At least 6 characters',
            controller: _passwordController,
            errorText: _passwordError,
            obscureText: !_passwordVisible,
            textInputAction: TextInputAction.next,
            prefixIcon: Icons.lock_outline_rounded,
            onChanged: (_) {
              setState(() {
                _passwordError = null;
                if (_confirmPasswordError == 'Passwords do not match') {
                  _confirmPasswordError = null;
                }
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
          const SizedBox(height: 14),
          CustomTextField(
            label: 'Confirm password',
            hintText: 'Enter your password again',
            controller: _confirmPasswordController,
            errorText: _confirmPasswordError,
            obscureText: !_confirmPasswordVisible,
            textInputAction: TextInputAction.done,
            prefixIcon: Icons.lock_outline_rounded,
            onChanged: (_) {
              if (_confirmPasswordError != null) {
                _clearFieldError(() => _confirmPasswordError = null);
              } else {
                setState(() {});
              }
            },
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
          const SizedBox(height: 17),
          RoleToggle(
            selectedRole: _selectedRole,
            onChanged: (role) => setState(() => _selectedRole = role),
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Register',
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
