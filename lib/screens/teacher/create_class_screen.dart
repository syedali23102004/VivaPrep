import 'package:flutter/material.dart';

import '../../data/subjects.dart';
import '../../models/subject.dart';
import '../../services/auth_service.dart';
import '../../services/class_service.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/primary_button.dart';

class CreateClassScreen extends StatefulWidget {
  const CreateClassScreen({super.key, required this.user});

  final AuthUser user;

  @override
  State<CreateClassScreen> createState() => _CreateClassScreenState();
}

class _CreateClassScreenState extends State<CreateClassScreen> {
  final _nameController = TextEditingController();
  Subject? _subject = subjects.isEmpty ? null : subjects.first;
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _createClass() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || _subject == null) {
      setState(() => _error = 'Enter a class name and select a subject.');
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      final classroom = await ClassService.instance.createClass(
        className: name,
        subject: _subject!,
        teacherName: widget.user.name,
      );
      if (!mounted) return;
      Navigator.pop(context, classroom);
    } on ClassServiceException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (error) {
      if (mounted) setState(() => _error = 'Could not create class: $error');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Create class')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomTextField(
                    label: 'Class name',
                    hintText: 'e.g. CS Semester 4',
                    controller: _nameController,
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _createClass(),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Subject',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<Subject>(
                    initialValue: _subject,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    items: subjects
                        .map(
                          (subject) => DropdownMenuItem(
                            value: subject,
                            child: Text(
                              subject.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: _isSaving
                        ? null
                        : (subject) => setState(() => _subject = subject),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    Text(_error!, style: TextStyle(color: colors.error)),
                  ],
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Create class',
                    isLoading: _isSaving,
                    onPressed: _isSaving ? null : _createClass,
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
