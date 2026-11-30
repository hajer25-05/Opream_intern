import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../di/auth_di.dart';
import '../widgets/expired_link_dialog.dart';
import '../widgets/forgot_form.dart';
import '../widgets/forgot_password_sent.dart';

const _kResendCooldown = 30;

final _emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

/// Forgot password (Figma 56:777 student / 73:6514 mentor — identical).
///
/// Sends `POST /api/auth/forgot-password`, then shows a generic confirmation
/// that never reveals whether the email is registered.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _email = TextEditingController();
  final _focus = FocusNode();
  String? _error;
  bool _sending = false;
  bool _sent = false;
  String _sentTo = '';
  int _cooldown = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _email.dispose();
    _focus.dispose();
    super.dispose();
  }

  String? _validate(String v) {
    final email = v.trim();
    if (email.isEmpty) return 'Please enter your academic email.';
    if (!_emailRe.hasMatch(email)) return 'Please enter a valid email address.';
    return null;
  }

  Future<void> _submit() async {
    if (_sending) return;
    final email = _sent ? _sentTo : _email.text.trim();
    final error = _validate(email);
    if (error != null) {
      setState(() => _error = error);
      _focus.requestFocus();
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _sending = true;
    });
    try {
      await ref.read(forgotPasswordProvider)(email);
      _onSent(email);
    } catch (e) {
      final ex = AppException.from(e);
      // A "no such account" response must look exactly like success, so the
      // screen never reveals which emails are registered.
      if (_isAccountNotFound(ex)) {
        _onSent(email);
      } else if (mounted) {
        setState(() => _sending = false);
        showError(context, ex);
      }
    }
  }

  /// True only for an explicit "account not found" answer from the API: a
  /// USER/ACCOUNT_NOT_FOUND code, or a 404 that carries a JSON code/message.
  /// A bare 404 (no body — wrong base URL, missing route, proxy miss) or a
  /// route-not-found error is a real failure and is shown as an error.
  static bool _isAccountNotFound(AppException ex) {
    final code = (ex.code ?? '').toUpperCase();
    final msg = ex.message.toLowerCase();
    if (code.contains('ROUTE') ||
        msg.contains('route') ||
        msg.contains('cannot post')) {
      return false;
    }
    if (code.contains('USER_NOT_FOUND') ||
        code.contains('ACCOUNT_NOT_FOUND') ||
        code.contains('EMAIL_NOT_FOUND')) {
      return true;
    }
    if (ex.statusCode != 404) return false;
    // ApiException (data layer) falls back to 'Not found.' when the 404 had no JSON body.
    final hasJsonBody = ex.code != null || ex.message != 'Not found.';
    return hasJsonBody;
  }

  void _onSent(String email) {
    if (!mounted) return;
    final wasSent = _sent;
    setState(() {
      _sending = false;
      _sent = true;
      _sentTo = email;
    });
    _startCooldown();
    if (wasSent) showMessage(context, 'A new reset link is on its way.');
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _cooldown = _kResendCooldown);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _cooldown = math.max(0, _cooldown - 1));
      if (_cooldown == 0) t.cancel();
    });
  }

  void _backToLogin() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.login);
    }
  }

  void _useDifferentEmail() {
    _timer?.cancel();
    setState(() {
      _sent = false;
      _cooldown = 0;
      _error = null;
    });
    _focus.requestFocus();
  }

  Future<void> _explainExpired() async {
    final resend = await showDialog<bool>(
      context: context,
      builder: (_) => const ExpiredLinkDialog(),
    );
    if (resend == true && mounted) await _submit();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight),
              child: Center(
                child: Padding(
                  // Bottom is 8 px shorter to offset the 48 dp link row, keeping the
                  // centered content at the same position as the design.
                  padding: const EdgeInsets.only(top: 24, bottom: 16),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: _sent ? _buildSent() : _buildForm(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() => ForgotForm(
    key: const ValueKey('form'),
    controller: _email,
    focusNode: _focus,
    error: _error,
    sending: _sending,
    onChanged: (_) {
      if (_error != null) setState(() => _error = null);
    },
    onSubmit: _submit,
    onExplainExpired: _explainExpired,
    onBackToLogin: _backToLogin,
  );

  Widget _buildSent() => ForgotPasswordSent(
    key: const ValueKey('sent'),
    sentTo: _sentTo,
    cooldown: _cooldown,
    sending: _sending,
    onResend: _submit,
    onBackToLogin: _backToLogin,
    onUseDifferentEmail: _useDifferentEmail,
  );
}
