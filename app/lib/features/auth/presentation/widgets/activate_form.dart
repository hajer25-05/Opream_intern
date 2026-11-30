import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/components/components.dart';
import 'activation_error_banner.dart';
import 'activation_field_label.dart';
import 'activation_link_button.dart';
import 'activation_password_field.dart';
import 'activation_pill.dart';
import 'provisioned_id_card.dart';

const _kPrimary = Color(0xFF1D4DA1);
const _kPrimaryBorder = Color(0xFFEAF2FF);
const _kTextSecondary = Color(0xFF5B5454);
const _kError = Color(0xFFDC2626);
const _kAssets = 'assets/figma/activate';

/// Scaffold + scrollable body of the activation / password-reset screen
/// (design/specs/activate.md).
class ActivateForm extends StatelessWidget {
  const ActivateForm({
    super.key,
    required this.isReset,
    required this.isMentor,
    required this.linkBad,
    required this.email,
    required this.hasToken,
    required this.passwordController,
    required this.confirmController,
    required this.passwordFocus,
    required this.confirmFocus,
    required this.helperText,
    required this.busy,
    required this.onSubmit,
    required this.onReturnToLogin,
    required this.onPasteToken,
  });

  final bool isReset;
  final bool isMentor;
  final bool linkBad;
  final String? email;
  final bool hasToken;
  final TextEditingController passwordController;
  final TextEditingController confirmController;
  final FocusNode passwordFocus;
  final FocusNode confirmFocus;
  final String? helperText;
  final bool busy;
  final VoidCallback onSubmit;
  final VoidCallback onReturnToLogin;
  final VoidCallback onPasteToken;

  @override
  Widget build(BuildContext context) {
    final reset = isReset;
    return Scaffold(
      backgroundColor: Colors.white,
      body: DefaultTextStyle(
        // Replaces (not merges) the M3 body style: Figma text has 0 letter-spacing
        // and "auto" line height.
        style: const TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 12,
          color: Colors.black,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 15, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (linkBad) ...[
                  ActivationErrorBanner(isReset: reset),
                  const SizedBox(height: 34),
                ],
                ActivationPill(
                  text: reset
                      ? 'Account Password Reset'
                      : '${isMentor ? 'Mentor' : 'Student'} Account Activation & Password Setup',
                ),
                const SizedBox(height: 22),
                Text(
                  reset ? 'Reset Your Password' : 'Set Your Academic Password',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 22),
                // One string in a 300-wide box: it breaks after "college" as in
                // the design (line 1 is ~289px), and wraps naturally, with no
                // orphaned word, on narrow screens or with large text.
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 300),
                    child: Text(
                      reset
                          ? 'Create a new Password to sign in to your college Provisioned account.'
                          : 'Create Your new Password to activate your college Provisioned account.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: _kTextSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ProvisionedIdCard(email: email, hasToken: hasToken),
                const SizedBox(height: 30),
                const ActivationFieldLabel('New Password'),
                ActivationPasswordField(
                  controller: passwordController,
                  focusNode: passwordFocus,
                  hint: 'Enter at least 8 characters',
                  action: TextInputAction.next,
                  onSubmitted: (_) => confirmFocus.requestFocus(),
                ),
                const SizedBox(height: 13),
                const ActivationFieldLabel('Confirm password'),
                const SizedBox(height: 7),
                ActivationPasswordField(
                  controller: confirmController,
                  focusNode: confirmFocus,
                  hint: 'Re-enter your password',
                  action: TextInputAction.done,
                  onSubmitted: (_) => onSubmit(),
                ),
                const SizedBox(height: 7),
                // The helper slot is reserved so the button does not jump.
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 15),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 11),
                    child: Text(
                      helperText ?? '',
                      style: const TextStyle(fontSize: 12, color: _kError),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                AppPrimaryButton(
                  label: reset
                      ? 'Reset Password & Sign In'
                      : 'Activate Account & Sign In',
                  loading: busy,
                  onPressed: onSubmit,
                  borderColor: _kPrimaryBorder,
                  spinnerStrokeWidth: 2,
                  lineHeight: null,
                ),
                ActivationLinkButton(
                  icon: '$_kAssets/arrow_left.svg',
                  label: 'Return to login',
                  onTap: onReturnToLogin,
                ),
                // Any missing/bad link gets a way to paste a fresh code.
                if (!hasToken || linkBad)
                  Center(
                    child: TextButton(
                      onPressed: onPasteToken,
                      style: TextButton.styleFrom(foregroundColor: _kPrimary),
                      child: Text(
                        reset
                            ? 'I have a reset code'
                            : 'I have an activation code',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
