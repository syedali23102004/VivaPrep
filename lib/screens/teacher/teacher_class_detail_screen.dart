import 'package:flutter/material.dart';

import '../../models/class_member.dart';
import '../../models/class_room.dart';
import '../../services/class_service.dart';

class TeacherClassDetailScreen extends StatefulWidget {
  const TeacherClassDetailScreen({super.key, required this.classroom});

  final ClassRoom classroom;

  @override
  State<TeacherClassDetailScreen> createState() =>
      _TeacherClassDetailScreenState();
}

class _TeacherClassDetailScreenState extends State<TeacherClassDetailScreen> {
  bool _isDeleting = false;

  Future<void> _removeStudent(ClassMember member) async {
    final remove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove student?'),
        content: Text('${member.name} will be removed from this class.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (remove != true || !mounted) return;
    try {
      await ClassService.instance.removeStudent(
        classId: widget.classroom.classId,
        studentId: member.studentId,
      );
    } on ClassServiceException catch (error) {
      if (mounted) _showMessage(error.message);
    }
  }

  Future<void> _deleteClass() async {
    final delete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete class?'),
        content: const Text(
          'This removes the class, its join code, and all student memberships.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (delete != true || !mounted) return;

    setState(() => _isDeleting = true);
    try {
      await ClassService.instance.deleteClass(widget.classroom);
      if (mounted) Navigator.pop(context);
    } on ClassServiceException catch (error) {
      if (mounted) _showMessage(error.message);
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final classroom = widget.classroom;
    return Scaffold(
      appBar: AppBar(
        title: Text(classroom.className),
        actions: [
          IconButton(
            tooltip: 'Delete class',
            onPressed: _isDeleting ? null : _deleteClass,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Text(
              '${classroom.subjectName}  •  Join code: ${classroom.joinCode}',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: StreamBuilder<List<ClassMember>>(
              stream: ClassService.instance.classMembers(classroom.classId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _Message(
                    icon: Icons.cloud_off_outlined,
                    text: 'Could not load students. Check your connection.',
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final members = snapshot.data ?? const <ClassMember>[];
                if (members.isEmpty) {
                  return const _Message(
                    icon: Icons.people_outline_rounded,
                    text: 'No students have joined this class yet.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: members.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final member = members[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(
                            member.name.isEmpty
                                ? '?'
                                : member.name[0].toUpperCase(),
                          ),
                        ),
                        title: Text(member.name),
                        subtitle: Text(
                          member.username.isEmpty
                              ? 'Username unavailable'
                              : '@${member.username}',
                        ),
                        trailing: IconButton(
                          tooltip: 'Remove student',
                          onPressed: () => _removeStudent(member),
                          icon: Icon(
                            Icons.person_remove_outlined,
                            color: colors.error,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
