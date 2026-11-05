import 'package:flutter/material.dart';

import '../../models/quiz_attempt.dart';
import '../../services/auth_service.dart';
import '../../services/attempt_service.dart';
import 'student_home_tab.dart';
import 'student_profile_tab.dart';
import 'practice_tab.dart';
import 'progress_tab.dart';
import 'student_classes_tab.dart';

class StudentShell extends StatefulWidget {
  const StudentShell({
    super.key,
    required this.user,
    required this.isDarkMode,
    required this.onThemeModeChanged,
  });

  final AuthUser user;
  final bool isDarkMode;
  final Future<void> Function(bool) onThemeModeChanged;

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int _selectedIndex = 0;
  late Stream<List<QuizAttempt>> _attemptsStream;

  @override
  void initState() {
    super.initState();
    _attemptsStream = AttemptService.instance.attemptsStream();
  }

  void _retryAttemptsStream() {
    setState(() => _attemptsStream = AttemptService.instance.attemptsStream());
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tabs = [
      StudentHomeTab(user: widget.user, attemptsStream: _attemptsStream),
      const PracticeTab(),
      StudentClassesTab(user: widget.user),
      ProgressTab(
        attemptsStream: _attemptsStream,
        onPractice: () => setState(() => _selectedIndex = 1),
        onRetry: _retryAttemptsStream,
      ),
      StudentProfileTab(
        user: widget.user,
        isDarkMode: widget.isDarkMode,
        onThemeModeChanged: widget.onThemeModeChanged,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        backgroundColor: colors.surface,
        indicatorColor: colors.primary.withValues(alpha: 0.14),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center_rounded),
            label: 'Practice',
          ),
          NavigationDestination(
            icon: Icon(Icons.class_outlined),
            selectedIcon: Icon(Icons.class_rounded),
            label: 'Classes',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
