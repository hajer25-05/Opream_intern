import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'forgot_banner.dart';
import 'forgot_headline.dart';
import 'forgot_link_row.dart';
import 'forgot_primary_button.dart';

const _kMuted = Color(0x875B5454); // #5B5454 @ 53%

/// "Check your email" confirmation shown after the reset link was requested.
class ForgotPasswordSent extends StatelessWidget {
  const ForgotPasswordSent({
    super.key,
    required this.sentTo,
    required this.cooldown,
    required this.sending,
    required this.onResend,
    required this.onBackToLogin,
    required this.onUseDifferentEmail,
  });

  final String sentTo;
  final int cooldown;
  final bool sending;
  final VoidCallback onResend;
  final VoidCallback onBackToLogin;
  final VoidCallback onUseDifferentEmail;

  @override
  Widget build(BuildContext context) {
    final canResend = cooldown == 0 && !sending;
    final m = cooldown ~/ 60, s = (cooldown % 60).toString().padLeft(2, '0');
    return Column(
      key: const ValueKey('sent'),
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 50,
          height: 50,
          child: Center(
            child: Icon(
              Icons.mark_email_read_outlined,
              size: 28,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 11),
        const ForgotTitle('Check your email'),
        const SizedBox(height: 30),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'If an account exists for '),
                TextSpan(
                  text: sentTo,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const TextSpan(
                  text:
                      ', you will receive password reset instructions shortly.',
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              height: 1.21,
              letterSpacing: 0,
              fontSize: 16,
              color: _kMuted,
            ),
          ),
        ),
        const SizedBox(height: 16),
        ForgotBanner(
          text: sending
              ? 'Sending a new link…'
              : canResend
              ? "Didn't get it? Tap to resend"
              : "Didn't get it? Resend in $m:$s",
          onTap: canResend ? onResend : null,
        ),
        const SizedBox(height: 12),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 30),
          child: Text(
            'Check your spam folder. The link expires soon and can be used only once.',
            textAlign: TextAlign.center,
            style: TextStyle(
              height: 1.21,
              letterSpacing: 0,
              fontSize: 13,
              color: _kMuted,
            ),
          ),
        ),
        const SizedBox(height: 48),
        ForgotPrimaryButton(label: 'Back to Login', onPressed: onBackToLogin),
        const SizedBox(height: 15), // 15 + 12 link padding = 27 px visual gap
        ForgotLinkRow(
          label: 'Use a different email',
          onTap: onUseDifferentEmail,
        ),
      ],
    );
  }
}
