import 'package:flutter/material.dart';

import '../../data/question_bank.dart';
import '../../models/question.dart';
import '../../theme/app_colors.dart';
import '../../widgets/learning_widgets.dart';

class AnswerReviewScreen extends StatelessWidget {
  const AnswerReviewScreen({
    super.key,
    required this.questions,
    required this.selectedAnswers,
  });

  final List<Question> questions;
  final List<int?> selectedAnswers;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Review answers')),
      body: AppContentFrame(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          itemCount: questions.length,
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            final question = questions[index];
            final selected = selectedAnswers[index];
            final correct = selected == question.correctIndex;
            final statusColor = correct ? AppColors.success : colors.error;
            return Container(
              padding: const EdgeInsets.all(19),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x10111111),
                    blurRadius: 15,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Question ${index + 1} of $kQuizLength · ${question.topic}',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ),
                      Icon(
                        correct
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        size: 19,
                        color: statusColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    question.text,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _AnswerLine(
                    label: 'Your answer',
                    value: selected == null
                        ? 'Not answered'
                        : question.options[selected],
                    color: correct ? colors.primary : colors.error,
                  ),
                  const SizedBox(height: 8),
                  _AnswerLine(
                    label: 'Correct answer',
                    value: question.options[question.correctIndex],
                    color: AppColors.success,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    question.explanation,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(height: 1.45),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AnswerLine extends StatelessWidget {
  const _AnswerLine({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 105,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
