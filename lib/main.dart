import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/student/student_shell.dart';
import 'screens/teacher_home.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';
import 'utils/session_actions.dart';
import 'widgets/session_loading_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const VivaPrepApp());
}

class VivaPrepApp extends StatefulWidget {
  const VivaPrepApp({super.key, this.authStateChanges});

  final Stream<User?>? authStateChanges;

  @override
  State<VivaPrepApp> createState() => _VivaPrepAppState();
}

class _VivaPrepAppState extends State<VivaPrepApp> {
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      if (!mounted) return;
      final isDarkMode = preferences.getBool('darkMode') ?? false;
      if (!mounted) return;
      setState(() => _isDarkMode = isDarkMode);
    } catch (error) {
      debugPrint('Could not load theme preference: $error');
    }
  }

  Future<void> _setDarkMode(bool isDarkMode) async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    final saved = await preferences.setBool('darkMode', isDarkMode);
    if (!mounted) return;
    if (!saved) throw StateError('Could not save the theme preference.');
    setState(() => _isDarkMode = isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VivaPrep',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: _AuthRouter(
        authStateChanges: widget.authStateChanges,
        isDarkMode: _isDarkMode,
        onThemeModeChanged: _setDarkMode,
      ),
    );
  }
}

class _AuthRouter extends StatelessWidget {
  const _AuthRouter({
    this.authStateChanges,
    required this.isDarkMode,
    required this.onThemeModeChanged,
  });

  final Stream<User?>? authStateChanges;
  final bool isDarkMode;
  final Future<void> Function(bool) onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: authStateChanges ?? FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.hasError) {
          return SessionMessageView(
            icon: Icons.cloud_off_rounded,
            title: 'Could not check your sign-in',
            message: 'Check your connection and restart the app.',
            onLogout: () => logoutFromSession(context),
          );
        }
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const SessionLoadingView(message: 'Checking your account...');
        }

        final user = authSnapshot.data;
        if (user == null) return const LoginScreen();
        return _UserRoleRouter(
          key: ValueKey(user.uid),
          user: user,
          isDarkMode: isDarkMode,
          onThemeModeChanged: onThemeModeChanged,
        );
      },
    );
  }
}

class _UserRoleRouter extends StatefulWidget {
  const _UserRoleRouter({
    super.key,
    required this.user,
    required this.isDarkMode,
    required this.onThemeModeChanged,
  });

  final User user;
  final bool isDarkMode;
  final Future<void> Function(bool) onThemeModeChanged;

  @override
  State<_UserRoleRouter> createState() => _UserRoleRouterState();
}

class _UserRoleRouterState extends State<_UserRoleRouter> {
  late Future<AuthUser> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _loadProfile();
  }

  Future<AuthUser> _loadProfile() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.user.uid)
        .get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) {
      throw StateError('Your account profile could not be found.');
    }
    final role = data['role'];
    if (role is! String || (role != 'Student' && role != 'Teacher')) {
      throw StateError('Your account has an invalid or unsupported role.');
    }
    return AuthUser(
      name: data['name'] is String && (data['name'] as String).trim().isNotEmpty
          ? (data['name'] as String).trim()
          : widget.user.displayName?.trim().isNotEmpty == true
          ? widget.user.displayName!.trim()
          : 'VivaPrep User',
      username: data['username'] is String ? data['username'] as String : '',
      email: data['email'] is String
          ? data['email'] as String
          : widget.user.email ?? '',
      role: role,
    );
  }

  void _retry() {
    setState(() => _profileFuture = _loadProfile());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AuthUser>(
      future: _profileFuture,
      builder: (context, profileSnapshot) {
        if (profileSnapshot.connectionState == ConnectionState.waiting) {
          return const SessionLoadingView(message: 'Loading your profile...');
        }
        if (profileSnapshot.hasError) {
          return SessionMessageView(
            icon: Icons.person_off_rounded,
            title: 'Could not load your profile',
            message: profileSnapshot.error.toString(),
            onRetry: _retry,
            onLogout: () => logoutFromSession(context),
          );
        }

        final profile = profileSnapshot.data!;
        return switch (profile.role) {
          'Student' => StudentShell(
            user: profile,
            isDarkMode: widget.isDarkMode,
            onThemeModeChanged: widget.onThemeModeChanged,
          ),
          'Teacher' => TeacherHome(user: profile),
          _ => const SizedBox.shrink(),
        };
      },
    );
  }
}
