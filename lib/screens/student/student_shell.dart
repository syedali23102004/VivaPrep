import 'package:flutter/material.dart';

import '../../models/quiz_attempt.dart';
import '../../services/auth_service.dart';
import '../../services/attempt_service.dart';
import '../../widgets/learning_widgets.dart';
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
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;
    final tabs = [
      StudentHomeTab(
        user: widget.user,
        attemptsStream: _attemptsStream,
        onRetryAttempts: _retryAttemptsStream,
      ),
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
      backgroundColor: backgroundColor,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SizedBox.expand(
            child: IndexedStack(index: _selectedIndex, children: tabs),
          ),
        ),
      ),
      bottomNavigationBar: FloatingBottomNav(
        selectedIndex: _selectedIndex,
        onSelected: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}
