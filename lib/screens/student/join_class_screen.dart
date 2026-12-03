import 'package:flutter/material.dart';

import '../../services/class_service.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/learning_widgets.dart';
import '../../widgets/primary_button.dart';
import '../../utils/class_join_code.dart';

class JoinClassScreen extends StatefulWidget {
  const JoinClassScreen({super.key});

  @override
  State<JoinClassScreen> createState() => _JoinClassScreenState();
}

class _JoinClassScreenState extends State<JoinClassScreen> {
  final _codeController = TextEditingController();
  bool _isJoining = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _joinClass() async {
    final code = _codeController.text.trim().toUpperCase();
    if (!isValidClassJoinCode(code)) {
      setState(() => _error = 'Enter a valid 6-character code.');
      return;
    }
    setState(() {
      _error = null;
      _isJoining = true;
    });
    try {
      await ClassService.instance.joinClass(code);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('You joined the class.')));
      Navigator.pop(context, true);
    } on ClassServiceException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (error) {
      if (mounted) setState(() => _error = 'Could not join class: $error');
    } finally {
      if (mounted) setState(() => _isJoining = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Join a class')),
      body: SafeArea(
        child: AppContentFrame(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Icon(Icons.key_rounded, size: 31),
                ),
                const SizedBox(height: 20),
                Text(
                  'Join your class',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontSize: 32,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter the 6-character code shared by your teacher.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 22),
                CustomTextField(
                  label: 'Join code',
                  hintText: 'e.g. ABC234',
                  controller: _codeController,
                  onChanged: (value) {
                    final upper = value.toUpperCase();
                    if (upper != value) {
                      _codeController.value = TextEditingValue(
                        text: upper,
                        selection: TextSelection.collapsed(
                          offset: upper.length,
                        ),
                      );
                    }
                    if (_error != null) setState(() => _error = null);
                  },
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _joinClass(),
                  prefixIcon: Icons.key_rounded,
                  errorText: _error,
                ),
                const SizedBox(height: 22),
                PrimaryButton(
                  label: 'Join class',
                  isLoading: _isJoining,
                  onPressed: _isJoining ? null : _joinClass,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
