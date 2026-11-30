import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/router/routes.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../di/auth_di.dart';
import '../providers/activation_token.dart';
import '../providers/auth_controller.dart';
import '../widgets/activate_form.dart';
import '../widgets/activation_code_dialog.dart';

const _kLengthError = 'Please enter 8-50 characters';
const _kMismatchError = 'Passwords do not match.';

/// Account activation / password reset ("Set Your Academic Password").
/// Figma frames 56:830 (student) and 73:6546 (mentor, visually identical).
class ActivateScreen extends ConsumerStatefulWidget {
  const ActivateScreen({super.key, this.token, this.isReset = false});

  /// Token from the emailed link (activation or password reset).
  final String? token;

  /// true = password reset flow (POST /api/auth/reset-password), false = activation.
  final bool isReset;

  @override
  ConsumerState<ActivateScreen> createState() => _ActivateScreenState();
}

class _ActivateScreenState extends ConsumerState<ActivateScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  String? _token;
  late ActivationTokenInfo _info;
  bool _serverRejected = false;
  bool _submitted = false;
  bool _busy = false;
  String? _serverError;

  @override
  void initState() {
    super.initState();
    _setToken(widget.token);
    _password.addListener(_revalidate);
    _confirm.addListener(_revalidate);
  }

  @override
  void didUpdateWidget(covariant ActivateScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.token != widget.token) {
      setState(() => _setToken(widget.token));
    }
  }

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  void _setToken(String? token) {
    final t = token?.trim();
    _token = (t == null || t.isEmpty) ? null : t;
    _info = ActivationTokenInfo.parse(_token);
    _serverRejected = false;
  }

  void _revalidate() {
    if (_submitted || _serverError != null) {
      setState(() => _serverError = null);
    }
  }

  bool get _linkBad =>
      _serverRejected || _info.status != ActivationTokenStatus.ok;

  String? get _validationError {
    final p = _password.text;
    final c = _confirm.text;
    if (p.length < 8 || p.length > 50 || c.length < 8 || c.length > 50) {
      return _kLengthError;
    }
    if (p != c) return _kMismatchError;
    return null;
  }

  String? get _helperText =>
      _serverError ?? (_submitted ? _validationError : null);

  // ------------------------------------------------------------------ actions

  Future<void> _pasteToken() async {
    // Same look as the shared `promptText`, but the dialog owns its controller:
    // `promptText` disposes it while the dialog's exit animation still uses it
    // ("TextEditingController was used after being disposed").
    final input = await showDialog<String>(
      context: context,
      builder: (_) => ActivationCodeDialog(
        title: widget.isReset ? 'Enter reset code' : 'Enter activation code',
      ),
    );
    if (input == null || !mounted) return;
    var token = input.trim();
    // Accept a whole link as well as a bare token.
    final uri = Uri.tryParse(token);
    final fromQuery = uri?.queryParameters['token'];
    if (fromQuery != null && fromQuery.isNotEmpty) token = fromQuery;
    setState(() {
      _setToken(token);
      _serverError = null;
    });
    if (_info.status == ActivationTokenStatus.expired) {
      showMessage(
        context,
        'This code has expired. Ask for a new link.',
        error: true,
      );
    } else if (_info.status == ActivationTokenStatus.invalid) {
      showMessage(context, 'This code is not valid.', error: true);
    }
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _submitted = true;
      _serverError = null;
    });
    if (_validationError != null) return;

    // No usable token yet: ask for one, then carry on with the same tap.
    if (_info.status == ActivationTokenStatus.missing) {
      await _pasteToken();
    } else if (_linkBad) {
      showMessage(
        context,
        widget.isReset
            ? 'This reset link has expired or is invalid. Request a new one, or paste a new code.'
            : 'This activation link has expired or is invalid. Contact your placement coordinator, or paste a new code.',
        error: true,
      );
      await _pasteToken();
    }
    if (!mounted || _linkBad) return;

    setState(() => _busy = true);
    final resetPassword = ref.read(resetPasswordProvider);
    final activateAccount = ref.read(activateAccountProvider);
    final password = _password.text;
    try {
      if (widget.isReset) {
        await resetPassword(token: _token!, password: password);
      } else {
        await activateAccount(token: _token!, password: password);
      }
    } catch (e) {
      if (!mounted) return;
      final err = AppException.from(e);
      setState(() {
        _busy = false;
        if (_isTokenError(err)) {
          _serverRejected = true;
        } else {
          _serverError = err.message;
        }
      });
      if (_isTokenError(err)) showMessage(context, err.message, error: true);
      return;
    }
    if (!mounted) return;
    await _signIn(password);
  }

  /// "& Sign In": signs in with the provisioned email when the token told us
  /// what it is (the router then redirects by role); otherwise goes to login.
  Future<void> _signIn(String password) async {
    final email = _info.email;
    if (email != null) {
      try {
        await ref
            .read(authControllerProvider.notifier)
            .login(email: email, password: password, rememberMe: false);
        if (!mounted) return;
        setState(() => _busy = false);
        // The router now redirects the signed-in user to their home screen.
        showMessage(
          context,
          widget.isReset ? 'Password updated.' : 'Account activated.',
        );
        return;
      } catch (_) {
        // Fall through to the login screen.
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    showMessage(
      context,
      widget.isReset
          ? 'Password updated. Please sign in.'
          : 'Account activated. Please sign in.',
    );
    context.go(Routes.login);
  }

  static bool _isTokenError(AppException e) {
    if (e.statusCode == 410) return true;
    final s = '${e.code ?? ''} ${e.message}'.toLowerCase();
    return s.contains('token') ||
        s.contains('expired') ||
        s.contains('invalid link');
  }

  // ------------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    return ActivateForm(
      isReset: widget.isReset,
      isMentor: _info.role == 'mentor',
      linkBad: _linkBad,
      email: _info.email,
      hasToken: _token != null,
      passwordController: _password,
      confirmController: _confirm,
      passwordFocus: _passwordFocus,
      confirmFocus: _confirmFocus,
      helperText: _helperText,
      busy: _busy,
      onSubmit: _submit,
      onReturnToLogin: () => context.go(Routes.login),
      onPasteToken: _pasteToken,
    );
  }
}
