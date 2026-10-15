import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _pressed = false;

  void _tapDown(TapDownDetails details) {
    if (widget.onPressed != null) setState(() => _pressed = true);
  }

  void _tapUp(TapUpDetails details) {
    if (!_pressed) return;
    setState(() => _pressed = false);
    widget.onPressed?.call();
  }

  void _tapCancel() {
    if (_pressed) setState(() => _pressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Semantics(
      button: true,
      enabled: widget.onPressed != null,
      label: widget.label,
      child: GestureDetector(
        onTapDown: _tapDown,
        onTapUp: _tapUp,
        onTapCancel: _tapCancel,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          transform: Matrix4.translationValues(
            _pressed ? 4 : 0,
            _pressed ? 4 : 0,
            0,
          ),
          width: double.infinity,
          height: 54,
          decoration: BoxDecoration(
            color: AppTheme.indigo,
            border: Border.all(
              color: AppTheme.border(brightness),
              width: AppTheme.borderWidth,
            ),
            borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
            boxShadow: _pressed ? const [] : [AppTheme.hardShadow(brightness)],
          ),
          child: Center(
            child: widget.isLoading
                ? SizedBox.square(
                    dimension: 21,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: brightness == Brightness.dark
                          ? AppTheme.cream
                          : Colors.white,
                    ),
                  )
                : Text(
                    widget.label,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
