import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/question_bank.dart';
import '../../models/question.dart';
import '../../models/subject.dart';
import '../../theme/app_theme.dart';
import '../../utils/flashcard_progress.dart';
import '../../widgets/app_buttons.dart';

class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({
    super.key,
    required this.subject,
    this.userId,
    this.questions,
  });

  final Subject subject;
  final String? userId;
  final List<Question>? questions;

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  late final String _userId;
  late List<Question> _questions;
  final Map<String, FlashcardStatus> _statuses = {};
  int _currentIndex = 0;
  bool _isLoading = true;
  bool _isFlipped = false;
  bool _isFinished = false;
  String? _storageWarning;

  @override
  void initState() {
    super.initState();
    _userId = widget.userId ?? _authenticatedUserId();
    _questions = List<Question>.unmodifiable(
      widget.questions ?? questionsFor(widget.subject.id),
    );
    _loadStatuses();
  }

  String _authenticatedUserId() {
    try {
      return FirebaseAuth.instance.currentUser?.uid ?? '';
    } catch (error) {
      debugPrint('Could not access the signed-in user for flashcards: $error');
      return '';
    }
  }

  Future<void> _loadStatuses() async {
    if (_userId.isEmpty || _questions.isEmpty) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    try {
      final preferences = await SharedPreferences.getInstance();
      for (final question in _questions) {
        final value = preferences.getString(_key(question));
        if (value == FlashcardStatus.known.name) {
          _statuses[question.id] = FlashcardStatus.known;
        } else if (value == FlashcardStatus.stillLearning.name) {
          _statuses[question.id] = FlashcardStatus.stillLearning;
        }
      }
      _questions = FlashcardProgress.orderQuestions(_questions, _statuses);
    } catch (error) {
      debugPrint('Could not load flashcard progress: $error');
      _storageWarning = 'Progress could not be loaded. You can still study.';
    }
    if (mounted) setState(() => _isLoading = false);
    if (mounted && _storageWarning != null) _showStorageWarning();
  }

  String _key(Question question) => FlashcardProgress.preferenceKey(
    userId: _userId,
    subjectId: widget.subject.id,
    questionId: question.id,
  );

  void _showStorageWarning() {
    final warning = _storageWarning;
    if (warning == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(warning)));
  }

  Future<void> _mark(FlashcardStatus status) async {
    final question = _questions[_currentIndex];
    _statuses[question.id] = status;
    if (_userId.isNotEmpty) {
      try {
        final preferences = await SharedPreferences.getInstance();
        final saved = await preferences.setString(_key(question), status.name);
        if (!saved) throw StateError('Flashcard progress was not saved.');
      } catch (error) {
        debugPrint('Could not save flashcard progress: $error');
        _storageWarning = 'Progress could not be saved on this device.';
        if (mounted) _showStorageWarning();
      }
    }

    if (!mounted) return;
    setState(() {
      _isFlipped = false;
      if (_currentIndex == _questions.length - 1) {
        _isFinished = true;
      } else {
        _currentIndex++;
      }
    });
  }

  void _reviewStillLearning() {
    final reviewQuestions = FlashcardProgress.orderQuestions(
      _questions
          .where(
            (question) =>
                _statuses[question.id] == FlashcardStatus.stillLearning,
          )
          .toList(),
      _statuses,
    );
    if (reviewQuestions.isEmpty) return;
    setState(() {
      _questions = reviewQuestions;
      _currentIndex = 0;
      _isFlipped = false;
      _isFinished = false;
    });
  }

  void _back() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text('${widget.subject.name} flashcards')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('${widget.subject.name} flashcards')),
        body: _EmptyFlashcards(onBack: _back),
      );
    }
    if (_isFinished) return _buildSummary();

    final question = _questions[_currentIndex];
    final progress = '${_currentIndex + 1} / ${_questions.length}';
    return Scaffold(
      appBar: AppBar(title: Text('${widget.subject.name} flashcards')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(progress, style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 14),
                  LinearProgressIndicator(
                    value: (_currentIndex + 1) / _questions.length,
                    color: widget.subject.color,
                    backgroundColor: colors.surfaceContainerHighest,
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: GestureDetector(
                      key: const ValueKey('flashcard'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _isFlipped = !_isFlipped),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: _isFlipped
                            ? _AnswerSide(
                                key: const ValueKey('answer'),
                                question: question,
                                subjectColor: widget.subject.color,
                              )
                            : _QuestionSide(
                                key: const ValueKey('question'),
                                question: question,
                                subjectColor: widget.subject.color,
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_isFlipped) ...[
                    AppPrimaryButton(
                      label: 'I knew it',
                      showArrow: false,
                      onPressed: () => _mark(FlashcardStatus.known),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => _mark(FlashcardStatus.stillLearning),
                        child: const Text('Still learning'),
                      ),
                    ),
                  ] else
                    Text(
                      'Tap the card to reveal the answer',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummary() {
    final known = _questions
        .where((question) => _statuses[question.id] == FlashcardStatus.known)
        .length;
    final stillLearning = _questions
        .where(
          (question) => _statuses[question.id] == FlashcardStatus.stillLearning,
        )
        .length;
    return Scaffold(
      appBar: AppBar(title: const Text('Flashcards complete')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.style_rounded,
                    size: 54,
                    color: widget.subject.color,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Study summary',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 18),
                  _SummaryLine(label: 'Known', count: known),
                  const SizedBox(height: 8),
                  _SummaryLine(label: 'Still learning', count: stillLearning),
                  const SizedBox(height: 26),
                  AppPrimaryButton(
                    label: 'Review still learning',
                    showArrow: false,
                    onPressed: stillLearning == 0 ? null : _reviewStillLearning,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _back,
                      child: const Text('Back'),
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

class _QuestionSide extends StatelessWidget {
  const _QuestionSide({
    super.key,
    required this.question,
    required this.subjectColor,
  });

  final Question question;
  final Color subjectColor;

  @override
  Widget build(BuildContext context) => _FlashcardSurface(
    subjectColor: subjectColor,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          question.topic,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: subjectColor,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 22),
        Text(
          question.text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(height: 1.35),
        ),
      ],
    ),
  );
}

class _AnswerSide extends StatelessWidget {
  const _AnswerSide({
    super.key,
    required this.question,
    required this.subjectColor,
  });

  final Question question;
  final Color subjectColor;

  @override
  Widget build(BuildContext context) => _FlashcardSurface(
    subjectColor: subjectColor,
    child: SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Answer',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: subjectColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            question.options[question.correctIndex],
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              height: 1.35,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            question.explanation,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ],
      ),
    ),
  );
}

class _FlashcardSurface extends StatelessWidget {
  const _FlashcardSurface({required this.subjectColor, required this.child});

  final Color subjectColor;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    height: double.infinity,
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(26),
      border: Border.all(
        color: subjectColor.withValues(alpha: 0.35),
        width: 1.3,
      ),
      boxShadow: const [
        BoxShadow(
          color: AppTheme.cardShadowColor,
          blurRadius: 16,
          offset: Offset(0, 5),
        ),
      ],
    ),
    child: child,
  );
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: Theme.of(context).textTheme.bodyLarge),
      Text(
        '$count',
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    ],
  );
}

class _EmptyFlashcards extends StatelessWidget {
  const _EmptyFlashcards({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.style_outlined, size: 44),
          const SizedBox(height: 12),
          const Text('Flashcards are not available for this subject yet.'),
          const SizedBox(height: 14),
          TextButton(onPressed: onBack, child: const Text('Back')),
        ],
      ),
    ),
  );
}
