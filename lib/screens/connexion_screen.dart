import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app/icons.dart';
import '../app/router.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../data/auth_service.dart';
import '../widgets/app_logo.dart';
import '../widgets/common.dart';

/// 6 · Connexion, étape 1 — the choice: Google or e-mail (one decision per
/// screen, in the spirit of the onboarding).
///
/// In demo mode (no [AuthService]) Google opens the app directly.
class ConnexionScreen extends StatefulWidget {
  const ConnexionScreen({super.key});

  @override
  State<ConnexionScreen> createState() => _ConnexionScreenState();
}

class _ConnexionScreenState extends State<ConnexionScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _google() async {
    final auth = AppScope.read(context).auth;
    if (auth == null) return _enterApp(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final ok = await auth.signInWithGoogle();
      if (ok && mounted) _enterApp(context);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _email({required bool signUp}) => Navigator.of(context).pushNamed(Routes.connexionEmail, arguments: signUp);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Container(
                          width: 220,
                          height: 220,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(color: AppColors.tealSoft, shape: BoxShape.circle),
                          child: const AppLogo(size: 96),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text('Mon Budget', textAlign: TextAlign.center, style: ts(30, weight: FontWeight.w800, letterSpacing: -0.6)),
                    const SizedBox(height: 8),
                    Text('Votre argent, enfin clair.', textAlign: TextAlign.center, style: ts(16, color: AppColors.slate)),
                  ],
                ),
              ),
              if (_error != null) ...[
                Text(_error!, textAlign: TextAlign.center, style: ts(12, weight: FontWeight.w600, color: AppColors.negative)),
                const SizedBox(height: 10),
              ],
              PrimaryButton(
                label: 'Continuer avec Google',
                leading: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: AppColors.navy)) : SvgPicture.string(googleLogoSvg, width: 20, height: 20),
                outlined: true,
                fg: AppColors.navy,
                onTap: _busy ? null : _google,
              ),
              const SizedBox(height: 12),
              PrimaryButton(label: 'Continuer avec l’e-mail', onTap: _busy ? null : () => _email(signUp: true)),
              const SizedBox(height: 8),
              _SwitchLine(text: 'Déjà un compte ?', link: 'Se connecter', onTap: _busy ? null : () => _email(signUp: false)),
            ],
          ),
        ),
      ),
    );
  }
}

/// 6 · Connexion, étape 2 — e-mail form, in sign-up or sign-in mode.
class EmailAuthScreen extends StatefulWidget {
  const EmailAuthScreen({super.key, this.signUp = true});

  /// Opens on the sign-up form (false: sign-in).
  final bool signUp;

  @override
  State<EmailAuthScreen> createState() => _EmailAuthScreenState();
}

class _EmailAuthScreenState extends State<EmailAuthScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pw = TextEditingController();
  late bool _signUp = widget.signUp;
  bool _showPw = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pw.dispose();
    super.dispose();
  }

  AuthService? get _auth => AppScope.read(context).auth;

  Future<void> _submit() async {
    final email = _email.text.trim();
    if ((_signUp && _name.text.trim().isEmpty) || email.isEmpty || _pw.text.isEmpty) {
      setState(() => _error = _signUp ? 'Renseignez votre nom, votre e-mail et un mot de passe.' : 'Renseignez votre e-mail et votre mot de passe.');
      return;
    }
    if (_signUp && _pw.text.length < 6) {
      setState(() => _error = 'Mot de passe trop court : au moins 6 caractères.');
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
      if (_signUp) {
        await auth.signUp(name: _name.text, email: email, password: _pw.text);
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
    if (email.isEmpty) {
      setState(() => _error = 'Saisissez d’abord votre e-mail, puis touchez « Oublié ? ».');
      return;
    }
    final auth = _auth;
    if (auth == null) return;
    try {
      await auth.sendPasswordReset(email);
      messenger.showSnackBar(SnackBar(content: Text('Lien de réinitialisation envoyé à $email')));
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
                child: SquareIconButton(icon: AppIcons.chevronLeft, label: 'Retour', strokeWidth: 2, onTap: () => Navigator.of(context).maybePop()),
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
                              Text(_signUp ? 'Créez votre compte' : 'Bon retour !', style: ts(28, weight: FontWeight.w800, letterSpacing: -0.5, height: 1.2)),
                              const SizedBox(height: 8),
                              Text(
                                _signUp ? 'C’est gratuit et prend moins d’une minute.' : 'Connectez-vous pour retrouver votre budget.',
                                style: ts(15, color: AppColors.slate, height: 1.45),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        if (_signUp) ...[
                          const FieldLabel('Votre nom'),
                          TextField(
                            controller: _name,
                            style: ts(16),
                            textCapitalization: TextCapitalization.words,
                            autofillHints: const [AutofillHints.name],
                            textInputAction: TextInputAction.next,
                            decoration: _decoration('ex. Awa Koné'),
                          ),
                          const SizedBox(height: 16),
                        ],
                        const FieldLabel('E-mail'),
                        TextField(
                          controller: _email,
                          style: ts(16),
                          keyboardType: TextInputType.emailAddress,
                          autocorrect: false,
                          autofillHints: const [AutofillHints.email],
                          textInputAction: TextInputAction.next,
                          decoration: _decoration('ex. awa@exemple.ci'),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Expanded(child: FieldLabel('Mot de passe')),
                            if (!_signUp)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 2),
                                child: InkWell(
                                  onTap: _busy ? null : _forgot,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    child: Text('Oublié ?', style: ts(13, weight: FontWeight.w600, color: AppColors.teal)),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        TextField(
                          controller: _pw,
                          style: ts(16),
                          obscureText: !_showPw,
                          autofillHints: [_signUp ? AutofillHints.newPassword : AutofillHints.password],
                          onSubmitted: (_) => _submit(),
                          decoration: _decoration(
                            _signUp ? 'Au moins 6 caractères' : 'Votre mot de passe',
                            suffix: IconButton(
                              tooltip: _showPw ? 'Masquer le mot de passe' : 'Afficher le mot de passe',
                              onPressed: () => setState(() => _showPw = !_showPw),
                              icon: const AppIcon(AppIcons.eye, size: 20, color: AppColors.muted),
                            ),
                          ),
                        ),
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
                label: _signUp ? 'Créer mon compte' : 'Se connecter',
                leading: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white)) : null,
                onTap: _busy ? null : _submit,
              ),
              const SizedBox(height: 8),
              _SwitchLine(
                text: _signUp ? 'Déjà un compte ?' : 'Pas encore de compte ?',
                link: _signUp ? 'Se connecter' : 'Créer un compte',
                onTap: _busy
                    ? null
                    : () => setState(() {
                        _signUp = !_signUp;
                        _error = null;
                      }),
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
