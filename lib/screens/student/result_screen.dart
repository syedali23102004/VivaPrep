import 'dart:math';

import 'package:flutter/material.dart';

import '../../data/subjects.dart';
import '../../models/question.dart';
import '../../models/quiz_attempt.dart';
import '../../models/subject.dart';
import '../../services/attempt_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_buttons.dart';
import 'answer_review_screen.dart';
import 'quiz_screen.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.subject,
    required this.questions,
    required this.selectedAnswers,
    this.saveAttempt,
  });

  final Subject subject;
  final List<Question> questions;
  final List<int?> selectedAnswers;
  final Future<void> Function(QuizAttempt)? saveAttempt;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late final int _score;
  late final int _total;
  late final QuizAttempt _attempt;
  bool _saving = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _total = widget.questions.length;
    _score = widget.questions
        .asMap()
        .entries
        .where(
          (entry) =>
              entry.key < widget.selectedAnswers.length &&
              widget.selectedAnswers[entry.key] == entry.value.correctIndex,
        )
        .length;
    _attempt = QuizAttempt(
      id: '${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(0x7fffffff)}',
      studentId: '',
      subjectId: widget.subject.id,
      subjectName: widget.subject.name,
      score: _score,
      total: _total,
      percentage: _total == 0 ? 0 : (_score * 100 / _total).round(),
      createdAt: null,
      questionResults: [
        for (var index = 0; index < widget.questions.length; index++)
          if (index < widget.selectedAnswers.length &&
              widget.selectedAnswers[index] != null)
            QuizQuestionResult(
              questionId: widget.questions[index].id,
              topic: widget.questions[index].topic,
              isCorrect:
                  widget.selectedAnswers[index] ==
                  widget.questions[index].correctIndex,
              subjectId: widget.questions[index].subjectId,
              subjectName:
                  _subjectName(widget.questions[index].subjectId) ??
                  widget.subject.name,
            ),
      ],
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _saveAttempt();
    });
  }

  String? _subjectName(String subjectId) {
    for (final subject in subjects) {
      if (subject.id == subjectId) return subject.name;
    }
    return null;
  }

  Future<void> _saveAttempt() async {
    if (_saving || _saved) return;
    setState(() => _saving = true);
    try {
      await (widget.saveAttempt?.call(_attempt) ??
          AttemptService.instance.saveAttempt(_attempt));
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saved = true;
      });
    } on AttemptException {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: const Text('Couldn’t save your score'),
          action: SnackBarAction(label: 'Retry', onPressed: _saveAttempt),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      debugPrint('Unexpected quiz score save error: $error');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: const Text('Couldn’t save your score'),
          action: SnackBarAction(label: 'Retry', onPressed: _saveAttempt),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final percentage = _total == 0 ? 0 : (_score * 100 / _total).round();
    final scoreColor = percentage >= 80
        ? AppTheme.correct
        : percentage >= 50
        ? AppTheme.subjectAmber
        : AppTheme.incorrect;
    final message = percentage >= 80
        ? 'Excellent'
        : percentage >= 50
        ? 'Good, keep practicing'
        : 'Needs more practice';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz results'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colors.outlineVariant),
                    boxShadow: const [
                      BoxShadow(
                        color: AppTheme.cardShadowColor,
                        blurRadius: 16,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: 168,
                        height: 168,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: percentage / 100),
                              duration: const Duration(milliseconds: 900),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, _) => SizedBox.expand(
                                child: CircularProgressIndicator(
                                  value: value,
                                  strokeWidth: 12,
                                  strokeCap: StrokeCap.round,
                                  backgroundColor: colors.outlineVariant,
                                  color: scoreColor,
                                ),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '$_score/$_total',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontSize: 32),
                                ),
                                Text(
                                  '$percentage%',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 23),
                      Text(
                        'You scored $_score/$_total',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scoreColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        widget.subject.name,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                AppPrimaryButton(
                  label: 'Retry',
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => QuizScreen(subject: widget.subject),
                    ),
                  ),
                ),
                const SizedBox(height: 11),
                AppSecondaryButton(
                  label: 'Review answers',
                  icon: const Icon(Icons.fact_check_outlined),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AnswerReviewScreen(
                        questions: widget.questions,
                        selectedAnswers: widget.selectedAnswers,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 11),
                TextButton.icon(
                  onPressed: () =>
                      Navigator.of(context).popUntil((route) => route.isFirst),
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('Back to subjects'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
