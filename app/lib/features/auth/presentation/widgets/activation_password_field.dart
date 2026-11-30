import 'package:flutter/material.dart';

import '../../../../shared/widgets/components/components.dart';

/// Obscured password field of the activation / reset screen (stroked underline).
class ActivationPasswordField extends StatelessWidget {
  const ActivationPasswordField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.action,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final TextInputAction action;
  final ValueChanged<String> onSubmitted;

  static const _primary = Color(0xFF1D4DA1);
  static const _textSecondary = Color(0xFF5B5454);
  static const _hint = Color(0xA15B5454);

  @override
  Widget build(BuildContext context) {
    return UnderlineTextField(
      controller: controller,
      focusNode: focusNode,
      iconAsset: 'assets/figma/activate/unlock.svg',
      hintText: hint,
      obscureText: true,
      maxLength: 50,
      textInputAction: action,
      onSubmitted: onSubmitted,
      underlineStyle: UnderlineStyle.stroked,
      fontSize: 12,
      textColor: Colors.black,
      hintColor: _hint,
      restColor: _textSecondary,
      focusColor: _primary,
    );
  }
}
