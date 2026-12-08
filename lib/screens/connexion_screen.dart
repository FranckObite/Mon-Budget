import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app/icons.dart';
import '../app/router.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../data/auth_service.dart';
import '../l10n/l10n.dart';
import '../widgets/common.dart';
import '../widgets/login_backdrop.dart';
import '../widgets/system_bars.dart';

/// 6 · Connexion — sign in right away (e-mail + password), or with Google.
/// Creating an account opens [EmailAuthScreen].
///
/// In demo mode (no [AuthService]) both buttons open the app directly.
class ConnexionScreen extends StatefulWidget {
  const ConnexionScreen({super.key});

  @override
  State<ConnexionScreen> createState() => _ConnexionScreenState();
}

class _ConnexionScreenState extends State<ConnexionScreen> with _EmailForm {
  bool _googleBusy = false;

  Future<void> _google() async {
    final auth = AppScope.read(context).auth;
    if (auth == null) return _enterApp(context);
    setState(() {
      _googleBusy = true;
      _error = null;
    });
    try {
      final ok = await auth.signInWithGoogle();
      if (ok && mounted) _enterApp(context);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _googleBusy = false);
    }
  }

  /// Soft filled field, without border (focused: thin teal outline).
  InputDecoration _filled(String hint, {Widget? suffix}) => InputDecoration(
    hintText: hint,
    hintStyle: ts(15, color: AppColors.muted),
    filled: true,
    fillColor: AppColors.background,
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    suffixIcon: suffix,
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.teal, width: 1.5)),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final busy = _busy || _googleBusy;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Light status-bar icons over the navy shape.
      value: appSystemUiStyle.copyWith(statusBarIconBrightness: Brightness.light, statusBarBrightness: Brightness.dark),
      child: Scaffold(
        backgroundColor: AppColors.surface,
        // The shapes stay still when the keyboard opens; the form scrolls instead.
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            const Positioned.fill(child: LoginBackdrop()),
            SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(28, 12, 28, 16 + keyboard),
                    sliver: SliverFillRemaining(
                      hasScrollBody: false,
                      child: AutofillGroup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Align(alignment: Alignment.centerLeft, child: LoginBrand()),
                            const Spacer(),
                            const SizedBox(height: 230),
                            Text(l.loginTitle, style: ts(40, weight: FontWeight.w800, letterSpacing: -1.2, height: 1.1)),
                            const SizedBox(height: 6),
                            Text(l.loginSub, style: ts(17, color: AppColors.slate)),
                            const SizedBox(height: 24),
                            TextField(
                              controller: _email,
                              style: ts(16),
                              keyboardType: TextInputType.emailAddress,
                              autocorrect: false,
                              autofillHints: const [AutofillHints.email],
                              textInputAction: TextInputAction.next,
                              decoration: _filled(l.email),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _pw,
                              style: ts(16),
                              obscureText: !_showPw,
                              autofillHints: const [AutofillHints.password],
                              onSubmitted: (_) => _submit(signUp: false),
                              decoration: _filled(
                                l.password,
                                suffix: IconButton(
                                  tooltip: _showPw ? l.hidePassword : l.showPassword,
                                  onPressed: () => setState(() => _showPw = !_showPw),
                                  icon: const AppIcon(AppIcons.eye, size: 20, color: AppColors.muted),
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: busy ? null : _forgot,
                                style: TextButton.styleFrom(foregroundColor: AppColors.teal, padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10)),
                                child: Text(l.forgotPassword, style: ts(13, weight: FontWeight.w600, color: AppColors.teal)),
                              ),
                            ),
                            if (_error != null) ...[
                              Text(_error!, style: ts(12, weight: FontWeight.w600, color: AppColors.negative)),
                              const SizedBox(height: 10),
                            ],
                            _BigButton(
                              label: l.signIn,
                              busy: _busy,
                              onTap: busy ? null : () => _submit(signUp: false),
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                const Expanded(child: Divider(color: AppColors.border)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Text(l.orSeparator, style: ts(13, color: AppColors.muted)),
                                ),
                                const Expanded(child: Divider(color: AppColors.border)),
                              ],
                            ),
                            const SizedBox(height: 18),
                            PrimaryButton(
                              label: l.continueGoogle,
                              leading: _googleBusy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: AppColors.navy)) : SvgPicture.string(googleLogoSvg, width: 20, height: 20),
                              outlined: true,
                              fg: AppColors.navy,
                              onTap: busy ? null : _google,
                            ),
                            const SizedBox(height: 6),
                            _SwitchLine(text: l.noAccountYet, link: l.createAnAccount, onTap: busy ? null : () => Navigator.of(context).pushNamed(Routes.connexionEmail, arguments: true)),
                          ],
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

/// Large rounded navy button of the sign-in screen (spinner while busy).
class _BigButton extends StatelessWidget {
  const _BigButton({required this.label, required this.busy, required this.onTap});
  final String label;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: onTap == null && !busy ? AppColors.navy.withValues(alpha: 0.4) : AppColors.navy,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: SizedBox(
          height: 58,
          child: Center(
            child: busy
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                : Text(label, style: ts(17, weight: FontWeight.w700, color: Colors.white)),
          ),
        ),
      ),
    );
  }
}

/// E-mail form shared by both screens: fields, submit and password reset.
mixin _EmailForm<T extends StatefulWidget> on State<T> {
  final _email = TextEditingController();
  final _pw = TextEditingController();
  bool _showPw = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _pw.dispose();
    super.dispose();
  }

  AuthService? get _auth => AppScope.read(context).auth;

  /// Signs in (or up, with [name]); opens the app once done.
  Future<void> _submit({required bool signUp, String name = ''}) async {
    final l = context.l10n;
    final email = _email.text.trim();
    if ((signUp && name.trim().isEmpty) || email.isEmpty || _pw.text.isEmpty) {
      setState(() => _error = signUp ? l.fillSignUp : l.fillSignIn);
      return;
    }
    if (signUp && _pw.text.length < 6) {
      setState(() => _error = l.passwordTooShort);
      return;
    }
    final auth = _auth;
    if (auth == null) return _enterApp(context);
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (signUp) {
        await auth.signUp(name: name, email: email, password: _pw.text);
      } else {
        await auth.signIn(email: email, password: _pw.text);
      }
      if (mounted) _enterApp(context);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgot() async {
    final email = _email.text.trim();
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    if (email.isEmpty) {
      setState(() => _error = l.emailFirst);
      return;
    }
    final auth = _auth;
    if (auth == null) return;
    try {
      await auth.sendPasswordReset(email);
      messenger.showSnackBar(SnackBar(content: Text(l.resetSent(email))));
    } on AuthFailure catch (e) {
      setState(() => _error = e.message);
    }
  }

  InputDecoration _decoration(String hint, {Widget? suffix}) => fieldDecoration(hint, suffix: suffix).copyWith(
    fillColor: AppColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.teal, width: 1.5)),
  );

  Widget _emailField() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FieldLabel(context.l10n.email),
      TextField(
        controller: _email,
        style: ts(16),
        keyboardType: TextInputType.emailAddress,
        autocorrect: false,
        autofillHints: const [AutofillHints.email],
        textInputAction: TextInputAction.next,
        decoration: _decoration(context.l10n.emailHint),
      ),
    ],
  );

  Widget _passwordLabel({required bool forgot}) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Expanded(child: FieldLabel(context.l10n.password)),
      if (forgot)
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: InkWell(
            onTap: _busy ? null : _forgot,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(context.l10n.forgot, style: ts(13, weight: FontWeight.w600, color: AppColors.teal)),
            ),
          ),
        ),
    ],
  );

  Widget _passwordField({required bool signUp, VoidCallback? onSubmitted}) => TextField(
    controller: _pw,
    style: ts(16),
    obscureText: !_showPw,
    autofillHints: [signUp ? AutofillHints.newPassword : AutofillHints.password],
    onSubmitted: (_) => onSubmitted != null ? onSubmitted() : _submit(signUp: signUp),
    decoration: _decoration(
      signUp ? context.l10n.passwordHintNew : context.l10n.passwordHint,
      suffix: IconButton(
        tooltip: _showPw ? context.l10n.hidePassword : context.l10n.showPassword,
        onPressed: () => setState(() => _showPw = !_showPw),
        icon: const AppIcon(AppIcons.eye, size: 20, color: AppColors.muted),
      ),
    ),
  );
}

/// 6 · Connexion, étape 2 — e-mail form, in sign-up or sign-in mode.
class EmailAuthScreen extends StatefulWidget {
  const EmailAuthScreen({super.key, this.signUp = true});

  /// Opens on the sign-up form (false: sign-in).
  final bool signUp;

  @override
  State<EmailAuthScreen> createState() => _EmailAuthScreenState();
}

class _EmailAuthScreenState extends State<EmailAuthScreen> with _EmailForm {
  final _name = TextEditingController();
  late bool _signUp = widget.signUp;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submitForm() => _submit(signUp: _signUp, name: _name.text);

  /// From sign-up, « Se connecter » goes back to the sign-in screen when it is
  /// underneath; otherwise the form switches mode.
  void _switchMode() {
    final navigator = Navigator.of(context);
    if (_signUp && navigator.canPop()) {
      navigator.pop();
      return;
    }
    setState(() {
      _signUp = !_signUp;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: SquareIconButton(icon: AppIcons.chevronLeft, label: context.l10n.back, strokeWidth: 2, onTap: () => Navigator.of(context).maybePop()),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(top: 28, bottom: 16),
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_signUp ? context.l10n.createYourAccount : context.l10n.welcomeBack, style: ts(28, weight: FontWeight.w800, letterSpacing: -0.5, height: 1.2)),
                              const SizedBox(height: 8),
                              Text(
                                _signUp ? context.l10n.signUpSub : context.l10n.signInSub,
                                style: ts(15, color: AppColors.slate, height: 1.45),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        if (_signUp) ...[
                          FieldLabel(context.l10n.yourName),
                          TextField(
                            controller: _name,
                            style: ts(16),
                            textCapitalization: TextCapitalization.words,
                            autofillHints: const [AutofillHints.name],
                            textInputAction: TextInputAction.next,
                            decoration: _decoration(context.l10n.nameHint),
                          ),
                          const SizedBox(height: 16),
                        ],
                        _emailField(),
                        const SizedBox(height: 16),
                        _passwordLabel(forgot: !_signUp),
                        _passwordField(signUp: _signUp, onSubmitted: _submitForm),
                        if (_error != null) ...[
                          const SizedBox(height: 10),
                          Text(_error!, style: ts(12, weight: FontWeight.w600, color: AppColors.negative)),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              PrimaryButton(
                label: _signUp ? context.l10n.createMyAccount : context.l10n.signIn,
                leading: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white)) : null,
                onTap: _busy ? null : _submitForm,
              ),
              const SizedBox(height: 8),
              _SwitchLine(
                text: _signUp ? context.l10n.haveAccount : context.l10n.noAccountYet,
                link: _signUp ? context.l10n.signIn : context.l10n.createAnAccount,
                onTap: _busy ? null : _switchMode,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Signed in: open the app and drop the sign-in screens from the history.
void _enterApp(BuildContext context) => Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (_) => false);

class _SwitchLine extends StatelessWidget {
  const _SwitchLine({required this.text, required this.link, required this.onTap});
  final String text;
  final String link;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('$text ', style: ts(14, color: AppColors.slate)),
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(link, style: ts(14, weight: FontWeight.w700, color: AppColors.teal)),
          ),
        ),
      ],
    );
  }
}

/// Google "G" mark (brand colours, as required by Google’s sign-in guidelines).
const googleLogoSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">'
    '<path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/>'
    '<path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/>'
    '<path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"/>'
    '<path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/>'
    '</svg>';
