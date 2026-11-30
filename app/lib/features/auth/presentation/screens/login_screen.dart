import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/feedback.dart';
import '../providers/auth_controller.dart';
import '../widgets/login_header.dart';
import '../widgets/login_sheet.dart';

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

/// Single login screen for students and mentors (the role is only known after
/// `/api/auth/me`). Uses the student copy from Figma frame 56:928.
/// On success the router redirects by role; this screen never navigates home.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  /// Guards against showing the same [AuthState.message] twice (initState
  /// callback + listener) before the controller has consumed it.
  AuthState? _messageShownFor;

  final _email = TextEditingController();
  final _password = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _rememberMe = false;
  bool _loading = false;
  String? _emailError;
  String? _passwordError;
  String? _formError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _maybeShowAuthMessage(ref.read(authControllerProvider));
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  /// Shows the one-shot "session expired" notice, then clears it in the
  /// controller so it never reappears (new screen instance, rebuilds, ...).
  void _maybeShowAuthMessage(AuthState state) {
    final message = state.message;
    if (message == null || identical(_messageShownFor, state)) return;
    _messageShownFor = state;
    showMessage(context, message);
    // Outside the current provider notification.
    Future.microtask(ref.read(authControllerProvider.notifier).consumeMessage);
  }

  bool _validate() {
    final email = _email.text.trim();
    String? emailError;
    if (email.isEmpty) {
      emailError = 'Please enter your academic email.';
    } else if (!_emailPattern.hasMatch(email)) {
      emailError = 'Please enter a valid email address.';
    }
    final passwordError = _password.text.isEmpty
        ? 'Please enter your password.'
        : null;
    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
      _formError = null;
    });
    if (emailError != null) {
      _emailFocus.requestFocus();
    } else if (passwordError != null) {
      _passwordFocus.requestFocus();
    }
    return emailError == null && passwordError == null;
  }

  Future<void> _submit() async {
    if (_loading || !_validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .login(
            email: _email.text.trim(),
            password: _password.text,
            rememberMe: _rememberMe,
          );
      TextInput.finishAutofillContext();
      // The router redirects to the role's home on the new auth state.
    } catch (e) {
      if (mounted) setState(() => _formError = AppException.from(e).message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openForgotPassword() => context.push(Routes.forgotPassword);

  void _openActivation() => context.push(Routes.activate);

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(
      authControllerProvider,
      (_, next) => _maybeShowAuthMessage(next),
    );
    final topInset = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        // Header and sheet scroll together, so short viewports (landscape +
        // keyboard) scroll the header away instead of overflowing.
        body: CustomScrollView(
          physics: const ClampingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo top sits 62 px below the screen top (status bar included).
                  SizedBox(height: topInset + (62 - topInset).clamp(8.0, 62.0)),
                  const LoginHeader(),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(30),
                      ),
                      child: ColoredBox(
                        color: AppColors.background,
                        child: AutofillGroup(
                          child: LoginSheet(
                            emailController: _email,
                            passwordController: _password,
                            emailFocus: _emailFocus,
                            passwordFocus: _passwordFocus,
                            emailError: _emailError,
                            passwordError: _passwordError,
                            formError: _formError,
                            loading: _loading,
                            rememberMe: _rememberMe,
                            onRememberMeChanged: _loading
                                ? null
                                : (v) => setState(() => _rememberMe = v),
                            onClearEmailError: () =>
                                setState(() => _emailError = _formError = null),
                            onClearPasswordError: () => setState(
                              () => _passwordError = _formError = null,
                            ),
                            onSubmit: _submit,
                            onForgotPassword: _openForgotPassword,
                            onActivation: _openActivation,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
