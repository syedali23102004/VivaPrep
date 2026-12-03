import 'package:flutter/material.dart';

import '../../data/question_bank.dart';
import '../../models/question.dart';
import '../../models/quiz_attempt.dart';
import '../../models/subject.dart';
import '../../widgets/app_buttons.dart';
import 'quiz_option_card.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.subject,
    this.questions,
    this.saveAttempt,
  });

  final Subject subject;
  final List<Question>? questions;
  final Future<void> Function(QuizAttempt)? saveAttempt;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const _letters = ['A', 'B', 'C', 'D'];
  late final List<Question> _questions;
  late final List<int?> _selectedAnswers;
  int _currentIndex = 0;
  bool _showingQuitDialog = false;
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    _questions = widget.questions == null
        ? shuffledQuestionsFor(widget.subject.id)
        : List<Question>.from(widget.questions!, growable: false);
    if (_questions.isEmpty) {
      debugPrint('No local questions found for subject ${widget.subject.id}.');
    }
    _selectedAnswers = List<int?>.filled(_questions.length, null);
  }

  Future<void> _confirmQuit() async {
    if (_showingQuitDialog) return;
    _showingQuitDialog = true;
    final shouldQuit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quit quiz?'),
        content: const Text('Progress will be lost'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep going'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Quit quiz'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    _showingQuitDialog = false;
    if (shouldQuit != true) return;
    Navigator.of(context).pop();
  }

  void _selectAnswer(int answerIndex) {
    if (_currentIndex < 0 || _currentIndex >= _selectedAnswers.length) return;
    if (answerIndex < 0 || answerIndex >= _letters.length) return;
    if (_selectedAnswers[_currentIndex] != null) return;
    setState(() => _selectedAnswers[_currentIndex] = answerIndex);
  }

  void _advance() {
    if (_questions.isEmpty) return;
    if (_currentIndex >= _questions.length) return;
    if (_currentIndex == _questions.length - 1) {
      if (_finishing) return;
      _finishing = true;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ResultScreen(
            subject: widget.subject,
            questions: List<Question>.unmodifiable(_questions),
            selectedAnswers: List<int?>.unmodifiable(_selectedAnswers),
            saveAttempt: widget.saveAttempt,
          ),
        ),
      );
      return;
    }
    setState(() => _currentIndex++);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.subject.name)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.menu_book_outlined, size: 44),
                const SizedBox(height: 12),
                Text(
                  'Questions for this subject are not available yet.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to practice'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final question = _questions[_currentIndex];
    final selectedAnswer = _selectedAnswers[_currentIndex];
    final isAnswered = selectedAnswer != null;
    final progress = (_currentIndex + 1) / _questions.length;

    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmQuit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.subject.name),
          leading: IconButton(
            tooltip: 'Close quiz',
            onPressed: _confirmQuit,
            icon: const Icon(Icons.close_rounded),
          ),
        ),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Question ${_currentIndex + 1} of ${_questions.length}',
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            Text(
                              '${(progress * 100).round()}%',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: colors.primary.withValues(
                              alpha: 0.13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, animation) {
                        final offset = Tween<Offset>(
                          begin: const Offset(0.05, 0),
                          end: Offset.zero,
                        ).animate(animation);
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: offset,
                            child: child,
                          ),
                        );
                      },
                      child: SingleChildScrollView(
                        key: ValueKey(question.id),
                        padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x10111111),
                                    blurRadius: 16,
                                    offset: Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      _QuestionChip(label: question.topic),
                                      const SizedBox(width: 8),
                                      _QuestionChip(label: question.difficulty),
                                    ],
                                  ),
                                  const SizedBox(height: 18),
                                  Text(
                                    question.text,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          fontSize: 23,
                                          fontWeight: FontWeight.w500,
                                          height: 1.28,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            for (
                              var optionIndex = 0;
                              optionIndex < question.options.length;
                              optionIndex++
                            ) ...[
                              QuizOptionCard(
                                letter: _letters[optionIndex],
                                text: question.options[optionIndex],
                                isSelected: selectedAnswer == optionIndex,
                                isCorrect:
                                    isAnswered &&
                                    optionIndex == question.correctIndex,
                                isWrong:
                                    isAnswered &&
                                    selectedAnswer == optionIndex &&
                                    optionIndex != question.correctIndex,
                                isLocked: isAnswered,
                                onTap: () => _selectAnswer(optionIndex),
                              ),
                              if (optionIndex < question.options.length - 1)
                                const SizedBox(height: 11),
                            ],
                            if (isAnswered) ...[
                              const SizedBox(height: 17),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: colors.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: colors.outlineVariant,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      selectedAnswer == question.correctIndex
                                          ? 'That’s right!'
                                          : 'Not quite',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            color:
                                                selectedAnswer ==
                                                    question.correctIndex
                                                ? colors.primary
                                                : colors.error,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      question.explanation,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(height: 1.45),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                    child: AppPrimaryButton(
                      onPressed: isAnswered ? _advance : null,
                      label: _currentIndex == _questions.length - 1
                          ? 'Finish'
                          : 'Next',
                      showArrow: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestionChip extends StatelessWidget {
  const _QuestionChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: colors.primary),
      ),
    );
  }
}
