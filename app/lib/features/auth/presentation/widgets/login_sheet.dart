import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/components/components.dart';
import 'forgot_password_link.dart';
import 'login_footer.dart';
import 'login_remember_me.dart';

const _assets = 'assets/figma/login';
const _labelStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w400,
  color: AppColors.textSecondary,
  height: 1.21,
);
const _errorStyle = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w400,
  color: AppColors.danger,
  height: 1.21,
);

/// The login sheet content: fields, remember-me, login button, footer.
class LoginSheet extends StatelessWidget {
  const LoginSheet({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.emailFocus,
    required this.passwordFocus,
    required this.emailError,
    required this.passwordError,
    required this.formError,
    required this.loading,
    required this.rememberMe,
    required this.onRememberMeChanged,
    required this.onClearEmailError,
    required this.onClearPasswordError,
    required this.onSubmit,
    required this.onForgotPassword,
    required this.onActivation,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final FocusNode emailFocus;
  final FocusNode passwordFocus;
  final String? emailError;
  final String? passwordError;
  final String? formError;
  final bool loading;
  final bool rememberMe;
  final ValueChanged<bool>? onRememberMeChanged;
  final VoidCallback onClearEmailError;
  final VoidCallback onClearPasswordError;
  final VoidCallback onSubmit;
  final VoidCallback onForgotPassword;
  final VoidCallback onActivation;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          // The button starts 2 px left of the fields (x 14 vs 16 in Figma),
          // so the column uses 14 on the start side and fields add 2.
          padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 136),
              // The visible labels are excluded from semantics; each field
              // carries its own label instead.
              _inset(
                const ExcludeSemantics(
                  child: Text('Academic Email', style: _labelStyle),
                ),
              ),
              _inset(
                UnderlineTextField(
                  label: 'Academic Email',
                  iconAsset: '$_assets/icon_user.svg',
                  cursorHeight: 18,
                  controller: emailController,
                  focusNode: emailFocus,
                  error: emailError,
                  readOnly: loading,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [
                    AutofillHints.email,
                    AutofillHints.username,
                  ],
                  onChanged: (_) {
                    if (emailError != null || formError != null) {
                      onClearEmailError();
                    }
                  },
                  onSubmitted: (_) => passwordFocus.requestFocus(),
                ),
              ),
              SizedBox(height: emailError == null ? 44 : 26),
              _inset(
                const ExcludeSemantics(
                  child: Text('Password', style: _labelStyle),
                ),
              ),
              _inset(
                UnderlineTextField(
                  label: 'Password',
                  iconAsset: '$_assets/icon_unlock.svg',
                  cursorHeight: 18,
                  controller: passwordController,
                  focusNode: passwordFocus,
                  error: passwordError,
                  readOnly: loading,
                  obscureText: true,
                  padding: const EdgeInsetsDirectional.fromSTEB(13, 13, 35, 14),
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onChanged: (_) {
                    if (passwordError != null || formError != null) {
                      onClearPasswordError();
                    }
                  },
                  onSubmitted: (_) => onSubmit(),
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 9),
                  child: RememberMeCheckbox(
                    value: rememberMe,
                    onChanged: onRememberMeChanged,
                  ),
                ),
              ),
              if (formError != null)
                _inset(
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      formError!,
                      style: _errorStyle.copyWith(fontSize: 14),
                    ),
                  ),
                ),
              SizedBox(height: formError == null ? 9 : 8),
              AppPrimaryButton(
                label: 'Login',
                loading: loading,
                onPressed: onSubmit,
              ),
              ForgotPasswordLink(onPressed: onForgotPassword),
            ],
          ),
        ),
        const Spacer(),
        // 24 px minimum gap and 18 px bottom margin, minus the footer hit-area
        // vertical padding of 12 px.
        const SizedBox(height: 12),
        LoginFooter(onTap: onActivation),
        SizedBox(height: 6 + bottomInset),
      ],
    );
  }

  /// Fields and labels sit at x=16; the column itself starts at x=14.
  static Widget _inset(Widget child) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 2),
    child: child,
  );
}
