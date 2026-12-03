import 'package:flutter/material.dart';

import '../../models/class_room.dart';
import '../../services/auth_service.dart';
import '../../services/class_service.dart';
import '../../widgets/learning_widgets.dart';
import 'join_class_screen.dart';

class StudentClassesTab extends StatelessWidget {
  const StudentClassesTab({super.key, required this.user});

  final AuthUser user;

  Future<void> _leaveClass(BuildContext context, ClassRoom classroom) async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave class?'),
        content: Text('You will leave ${classroom.className}.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (leave != true || !context.mounted) return;
    try {
      await ClassService.instance.leaveClass(classroom.classId);
    } on ClassServiceException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Classes'),
        actions: [
          IconButton(
            tooltip: 'Join class',
            onPressed: () => Navigator.push<bool>(
              context,
              MaterialPageRoute(builder: (_) => const JoinClassScreen()),
            ),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: AppContentFrame(
        child: StreamBuilder<List<ClassRoom>>(
          stream: ClassService.instance.studentClasses(
            ClassService.instance.currentUserId,
          ),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _ClassesMessage(
                icon: Icons.cloud_off_outlined,
                message: 'Could not load your classes. Check your connection.',
              );
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final classes = snapshot.data ?? const <ClassRoom>[];
            if (classes.isEmpty) {
              return _ClassesMessage(
                icon: Icons.class_outlined,
                message: 'You have not joined a class yet.',
                action: FilledButton.icon(
                  onPressed: () => Navigator.push<bool>(
                    context,
                    MaterialPageRoute(builder: (_) => const JoinClassScreen()),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Join class'),
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: classes.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final classroom = classes[index];
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 17,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: colors.primary.withValues(alpha: 0.22),
                      child: Icon(
                        Icons.school_rounded,
                        color: colors.onSurface,
                      ),
                    ),
                    title: Text(classroom.className),
                    subtitle: Text(
                      '${classroom.subjectName}\nTeacher: ${classroom.teacherName}',
                    ),
                    isThreeLine: true,
                    trailing: IconButton(
                      tooltip: 'Leave class',
                      onPressed: () => _leaveClass(context, classroom),
                      icon: const Icon(Icons.logout_rounded),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _ClassesMessage extends StatelessWidget {
  const _ClassesMessage({
    required this.icon,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 42, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 18), action!],
        ],
      ),
    ),
  );
}
