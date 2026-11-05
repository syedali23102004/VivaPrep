import 'package:flutter/material.dart';

import '../../data/subjects.dart';
import '../../models/quiz_attempt.dart';
import '../../models/subject.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/progress_calculator.dart';
import 'subject_card.dart';
import 'subject_screen.dart';

class StudentHomeTab extends StatefulWidget {
  const StudentHomeTab({
    super.key,
    required this.user,
    required this.attemptsStream,
  });

  final AuthUser user;
  final Stream<List<QuizAttempt>> attemptsStream;

  @override
  State<StudentHomeTab> createState() => _StudentHomeTabState();
}

class _StudentHomeTabState extends State<StudentHomeTab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _openSubject(Subject subject) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => SubjectScreen(subject: subject),
        transitionsBuilder: (_, animation, _, child) {
          final slide = Tween<Offset>(
            begin: const Offset(0, 0.035),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: slide, child: child),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final name = widget.user.name.trim().split(RegExp(r'\s+')).first;
    final filteredSubjects = subjects
        .where(
          (subject) =>
              subject.name.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList(growable: false);

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: CustomScrollView(
            key: const PageStorageKey<String>('student-home'),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                sliver: SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.bannerStart, AppTheme.bannerEnd],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: AppTheme.cardShadowColor,
                          blurRadius: 18,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 25,
                              backgroundColor: AppTheme.bannerForeground
                                  .withValues(alpha: 0.24),
                              child: Text(
                                widget.user.name.trim().isEmpty
                                    ? '?'
                                    : widget.user.name.trim()[0].toUpperCase(),
                                style: const TextStyle(
                                  color: AppTheme.bannerForeground,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Hi, $name 👋',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          color: AppTheme.bannerForeground,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Ready for your viva?',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: AppTheme.bannerForeground
                                              .withValues(alpha: 0.88),
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.auto_awesome_rounded,
                              color: AppTheme.bannerForeground,
                              size: 26,
                            ),
                          ],
                        ),
                        const SizedBox(height: 19),
                        StreamBuilder<List<QuizAttempt>>(
                          stream: widget.attemptsStream,
                          builder: (context, snapshot) {
                            final summary = snapshot.hasData
                                ? calculateProgress(snapshot.data!)
                                : null;
                            return _DailyGoalChip(
                              completed: summary?.completedToday ?? false,
                              streak: summary?.currentStreak,
                              unavailable: snapshot.hasError,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 22, 18, 0),
                sliver: SliverToBoxAdapter(
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: const [
                        BoxShadow(
                          color: AppTheme.cardShadowColor,
                          blurRadius: 14,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: TextField(
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Search subjects',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchQuery.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                onPressed: () =>
                                    setState(() => _searchQuery = ''),
                                icon: const Icon(Icons.close_rounded),
                              ),
                        filled: true,
                        fillColor: colors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
                          borderSide: BorderSide(
                            color: colors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Explore subjects',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        '${filteredSubjects.length} subjects',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              if (filteredSubjects.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 42,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'No subjects found',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Try a different search.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 220,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.15,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final subject = filteredSubjects[index];
                      final start = (index * 0.035).clamp(0.0, 0.72);
                      final end = (start + 0.36).clamp(0.01, 1.0);
                      final entrance = CurvedAnimation(
                        parent: _entranceController,
                        curve: Interval(start, end, curve: Curves.easeOutCubic),
                      );
                      return FadeTransition(
                        opacity: entrance,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.10),
                            end: Offset.zero,
                          ).animate(entrance),
                          child: SubjectCard(
                            subject: subject,
                            onTap: () => _openSubject(subject),
                          ),
                        ),
                      );
                    }, childCount: filteredSubjects.length),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DailyGoalChip extends StatelessWidget {
  const _DailyGoalChip({
    required this.completed,
    required this.streak,
    required this.unavailable,
  });

  final bool completed;
  final int? streak;
  final bool unavailable;

  @override
  Widget build(BuildContext context) {
    final streakText = unavailable
        ? 'Progress unavailable'
        : streak == null
        ? 'Loading streak'
        : '$streak ${streak == 1 ? 'day' : 'days'} streak';
    final goalText = unavailable
        ? 'Daily goal'
        : completed
        ? 'Today’s goal done'
        : '1 quiz today';
    return Container(
      constraints: const BoxConstraints(maxWidth: 360),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: AppTheme.bannerOverlay,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.bannerBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            completed
                ? Icons.check_circle_rounded
                : Icons.local_fire_department_rounded,
            color: AppTheme.bannerForeground,
            size: 18,
          ),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              '$goalText · $streakText',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppTheme.bannerForeground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
