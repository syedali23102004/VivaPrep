import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/class_room.dart';
import '../services/auth_service.dart';
import '../services/class_service.dart';
import 'teacher/create_class_screen.dart';
import 'teacher/teacher_class_detail_screen.dart';
import '../utils/session_actions.dart';

class TeacherHome extends StatefulWidget {
  const TeacherHome({super.key, required this.user});

  final AuthUser user;

  @override
  State<TeacherHome> createState() => _TeacherHomeState();
}

class _TeacherHomeState extends State<TeacherHome> {
  late Stream<List<ClassRoom>> _classesStream;

  @override
  void initState() {
    super.initState();
    _classesStream = _watchClasses();
  }

  Stream<List<ClassRoom>> _watchClasses() =>
      ClassService.instance.teacherClasses(ClassService.instance.currentUserId);

  void _retry() => setState(() => _classesStream = _watchClasses());

  Future<void> _openCreateClass() async {
    await Navigator.push<ClassRoom>(
      context,
      MaterialPageRoute(builder: (_) => CreateClassScreen(user: widget.user)),
    );
  }

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Join code copied.')));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher'),
        actions: [
          IconButton(
            tooltip: 'Create class',
            onPressed: _openCreateClass,
            icon: const Icon(Icons.add_rounded),
          ),
          IconButton(
            tooltip: 'Log out',
            onPressed: () => logoutFromSession(context),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateClass,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Create class'),
      ),
      body: StreamBuilder<List<ClassRoom>>(
        stream: _classesStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _TeacherClassesMessage(
              icon: Icons.cloud_off_rounded,
              title: 'Could not load your classes',
              message: 'Check your connection, then try again.',
              action: TextButton(
                onPressed: _retry,
                child: const Text('Try again'),
              ),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final classes = snapshot.data ?? const <ClassRoom>[];
          if (classes.isEmpty) {
            return _TeacherClassesMessage(
              icon: Icons.class_outlined,
              title: 'Welcome, ${widget.user.name}',
              message: 'Create your first class to share a join code.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: classes.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final classroom = classes[index];
              return Card(
                child: ListTile(
                  onTap: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          TeacherClassDetailScreen(classroom: classroom),
                    ),
                  ),
                  leading: CircleAvatar(
                    backgroundColor: colors.primary.withValues(alpha: 0.12),
                    child: Icon(Icons.class_rounded, color: colors.primary),
                  ),
                  title: Text(classroom.className),
                  subtitle: Text(
                    '${classroom.subjectName}\n'
                    'Join code: ${classroom.joinCode}  •  '
                    '${classroom.studentIds.length} students',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    tooltip: 'Copy join code',
                    onPressed: () => _copyCode(classroom.joinCode),
                    icon: const Icon(Icons.copy_rounded),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _TeacherClassesMessage extends StatelessWidget {
  const _TeacherClassesMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: Theme.of(
              context,
            ).colorScheme.primary.withValues(alpha: 0.12),
            child: Icon(
              icon,
              size: 32,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 12), action!],
        ],
      ),
    ),
  );
}
