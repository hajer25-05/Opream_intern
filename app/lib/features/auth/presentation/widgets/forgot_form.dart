import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'forgot_banner.dart';
import 'forgot_email_field.dart';
import 'forgot_header_icon.dart';
import 'forgot_headline.dart';
import 'forgot_link_row.dart';
import 'forgot_primary_button.dart';

/// The "enter your email" state of the forgot-password screen.
class ForgotForm extends StatelessWidget {
  const ForgotForm({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.error,
    required this.sending,
    required this.onChanged,
    required this.onSubmit,
    required this.onExplainExpired,
    required this.onBackToLogin,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String? error;
  final bool sending;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;
  final VoidCallback onExplainExpired;
  final VoidCallback onBackToLogin;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const ExcludeSemantics(child: ForgotHeaderIcon()),
        const SizedBox(height: 11),
        const ForgotTitle('Forgot password'),
        const SizedBox(height: 30),
        const ForgotSubtitle(
          'Enter your academic email to receive password reset instructions.',
        ),
        const SizedBox(height: 8),
        ForgotBanner(
          text: 'Previous link expired or invalid?',
          onTap: onExplainExpired,
        ),
        const SizedBox(height: 29),
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: EdgeInsetsDirectional.only(start: 30),
            child: Text(
              'Academic Email',
              style: TextStyle(
                height: 1.21,
                letterSpacing: 0,
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
        ForgotEmailField(
          controller: controller,
          focusNode: focusNode,
          hasError: error != null,
          enabled: !sending,
          onChanged: onChanged,
          onSubmitted: (_) => onSubmit(),
        ),
        if (error != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 30,
                top: 6,
                end: 16,
              ),
              child: Text(
                error!,
                style: const TextStyle(
                  height: 1.21,
                  letterSpacing: 0,
                  fontSize: 13,
                  color: AppColors.danger,
                ),
              ),
            ),
          ),
        SizedBox(height: error != null ? 30 : 49),
        ForgotPrimaryButton(
          label: 'Send Reset Link',
          loading: sending,
          onPressed: onSubmit,
        ),
        const SizedBox(height: 15), // 15 + 12 link padding = 27 px visual gap
        ForgotLinkRow(label: 'Back to Login', onTap: onBackToLogin),
      ],
    );
  }
}
