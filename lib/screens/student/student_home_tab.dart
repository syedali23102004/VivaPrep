import 'package:flutter/material.dart';

import '../../data/subjects.dart';
import '../../models/quiz_attempt.dart';
import '../../models/subject.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/progress_calculator.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/learning_widgets.dart';
import '../../widgets/profile_avatar.dart';
import 'subject_card.dart';
import 'subject_screen.dart';

class StudentHomeTab extends StatefulWidget {
  const StudentHomeTab({
    super.key,
    required this.user,
    required this.attemptsStream,
    required this.onRetryAttempts,
  });

  final AuthUser user;
  final Stream<List<QuizAttempt>> attemptsStream;
  final VoidCallback onRetryAttempts;

  @override
  State<StudentHomeTab> createState() => _StudentHomeTabState();
}

class _StudentHomeTabState extends State<StudentHomeTab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  String _searchQuery = '';
  String? _lastLoggedAttemptsError;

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

  double _progressFor(Subject subject, ProgressSummary? summary) {
    for (final item in summary?.subjects ?? const <SubjectProgress>[]) {
      if (item.subjectId == subject.id) {
        return item.averagePercentage.clamp(0, 100) / 100;
      }
    }
    return 0;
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
          constraints: const BoxConstraints(maxWidth: 480),
          child: CustomScrollView(
            key: const PageStorageKey<String>('student-home'),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ProfileAvatar(name: widget.user.name, size: 48),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hi, $name',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                Text(
                                  'Let’s make today count',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const [
                                BoxShadow(
                                  color: AppTheme.cardShadowColor,
                                  blurRadius: 12,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.notifications_none_rounded,
                              color: colors.onSurface,
                              size: 22,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Ready to ace your viva?',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontSize: 32, height: 1.08),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'A little practice today goes a long way.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 18),
                      GradientHeroCard(
                        eyebrow: 'Today’s practice',
                        title: 'Build confidence, one answer at a time',
                        subtitle: '10 min · Quick practice session',
                        action: SizedBox(
                          width: 158,
                          child: AppPrimaryButton(
                            label: 'Start now',
                            onPressed: subjects.isEmpty
                                ? null
                                : () => _openSubject(subjects.first),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      StreamBuilder<List<QuizAttempt>>(
                        stream: widget.attemptsStream,
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            final error = snapshot.error;
                            final errorText = error.toString();
                            if (_lastLoggedAttemptsError != errorText) {
                              debugPrint(
                                'Dashboard attempts stream error: $error',
                              );
                              _lastLoggedAttemptsError = errorText;
                            }
                            return _HomeErrorCard(
                              onRetry: widget.onRetryAttempts,
                            );
                          }
                          if (snapshot.connectionState ==
                                  ConnectionState.waiting &&
                              !snapshot.hasData) {
                            return const _HomeLoadingCard();
                          }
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
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 23, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: SectionHeader(title: 'Subject overview'),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 190,
                  child: StreamBuilder<List<QuizAttempt>>(
                    stream: widget.attemptsStream,
                    builder: (context, snapshot) {
                      final summary = snapshot.hasData
                          ? calculateProgress(snapshot.data!)
                          : null;
                      return ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        scrollDirection: Axis.horizontal,
                        itemCount: subjects.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final subject = subjects[index];
                          return SubjectProgressCard(
                            title: subject.name,
                            progress: _progressFor(subject, summary),
                            color:
                                AppTheme.subjectPastels[subject.paletteIndex],
                            caption: 'Avg. score',
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 13, 20, 0),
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
                            subjects.isEmpty
                                ? 'No subjects available'
                                : 'No subjects found',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subjects.isEmpty
                                ? 'Practice subjects could not be loaded.'
                                : 'Try a different search.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          if (subjects.isNotEmpty &&
                              _searchQuery.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: () =>
                                  setState(() => _searchQuery = ''),
                              child: const Text('Clear search'),
                            ),
                          ],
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

class _HomeLoadingCard extends StatelessWidget {
  const _HomeLoadingCard();

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(maxWidth: 360),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: AppTheme.bannerOverlay,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppTheme.bannerBorder),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox.square(
          dimension: 15,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 10),
        Text(
          'Loading your practice streak…',
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: AppTheme.bannerForeground),
        ),
      ],
    ),
  );
}

class _HomeErrorCard extends StatelessWidget {
  const _HomeErrorCard({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(13, 11, 8, 11),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Theme.of(context).colorScheme.error),
    ),
    child: Row(
      children: [
        Icon(
          Icons.cloud_off_rounded,
          size: 19,
          color: Theme.of(context).colorScheme.error,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            'Could not load your practice progress.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    ),
  );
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
