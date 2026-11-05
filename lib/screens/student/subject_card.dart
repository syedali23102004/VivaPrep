import 'package:flutter/material.dart';

import '../../data/question_bank.dart';
import '../../models/subject.dart';
import '../../theme/app_theme.dart';

class SubjectCard extends StatelessWidget {
  const SubjectCard({super.key, required this.subject, required this.onTap});

  final Subject subject;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gradient = AppTheme.subjectGradients[subject.paletteIndex];
    final colors = gradient;

    return Material(
      elevation: 5,
      shadowColor: colors.$2.withValues(alpha: 0.28),
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colors.$1, colors.$2],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final iconSize = constraints.maxWidth < 155 ? 38.0 : 42.0;
              return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned(
                    right: -9,
                    bottom: -13,
                    child: Icon(
                      subject.icon,
                      size: 88,
                      color: AppTheme.subjectCardIconDecoration,
                    ),
                  ),
                  Positioned(
                    left: 13,
                    top: 12,
                    child: Hero(
                      tag: 'subject-icon-${subject.id}',
                      child: Material(
                        color: Colors.transparent,
                        child: Container(
                          width: iconSize,
                          height: iconSize,
                          decoration: BoxDecoration(
                            color: AppTheme.subjectCardIconTint,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            subject.icon,
                            color: AppTheme.subjectCardForeground,
                            size: iconSize * 0.58,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 13,
                    right: 11,
                    bottom: 39,
                    child: Text(
                      subject.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppTheme.subjectCardForeground,
                        fontWeight: FontWeight.w700,
                        height: 1.16,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 13,
                    right: 47,
                    bottom: 14,
                    child: Text(
                      '$kQuizLength questions',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.subjectCardSecondaryText,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 10,
                    bottom: 9,
                    child: Container(
                      width: 29,
                      height: 29,
                      decoration: BoxDecoration(
                        color: AppTheme.subjectCardIconTint,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        size: 17,
                        color: AppTheme.subjectCardForeground,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
