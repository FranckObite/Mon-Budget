import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app/icons.dart';
import '../app/router.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../data/auth_service.dart';
import '../widgets/common.dart';

/// 6 · Connexion — authentification Firebase (spec 4, sécurité):
/// e-mail/mot de passe, création de compte, mot de passe oublié et Google.
///
/// In demo mode (no [AuthService]) any filled form opens the app.
class ConnexionScreen extends StatefulWidget {
  const ConnexionScreen({super.key});

  @override
  State<ConnexionScreen> createState() => _ConnexionScreenState();
}

class _ConnexionScreenState extends State<ConnexionScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pw = TextEditingController();
  bool _showPw = false;
  bool _signUp = false;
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

  void _enter() => Navigator.of(context).pushReplacementNamed(Routes.home);

  Future<void> _run(Future<bool> Function() action) async {
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final ok = await action();
      if (ok && mounted) _enter();
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _submit() {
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
    if (auth == null) return _enter();
    _run(() async {
      if (_signUp) {
        await auth.signUp(name: _name.text, email: email, password: _pw.text);
      } else {
        await auth.signIn(email: email, password: _pw.text);
      }
      return true;
    });
  }

  void _google() {
    final auth = _auth;
    if (auth == null) return _enter();
    _run(auth.signInWithGoogle);
  }

  Future<void> _forgot() async {
    final email = _email.text.trim();
    final messenger = ScaffoldMessenger.of(context);
    if (email.isEmpty) {
      setState(() => _error = 'Saisissez d’abord votre e-mail, puis touchez « Mot de passe oublié ? ».');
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

  void _toggleMode() => setState(() {
    _signUp = !_signUp;
    _error = null;
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 64),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 72,
                        height: 72,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(22)),
                        child: const AppIcon(AppIcons.wallet, size: 34, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Mon Budget',
                      textAlign: TextAlign.center,
                      style: ts(28, weight: FontWeight.w800, letterSpacing: -0.5),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Sachez à tout moment combien vous avez\ngagné, dépensé et ce qu’il vous reste.',
                      textAlign: TextAlign.center,
                      style: ts(14, color: AppColors.muted, height: 1.45),
                    ),
                    const SizedBox(height: 28),
                    AppCard(
                      radius: 24,
                      padding: const EdgeInsets.all(20),
                      child: AutofillGroup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_signUp) ...[
                              const FieldLabel('Votre nom'),
                              TextField(
                                controller: _name,
                                style: ts(15),
                                textCapitalization: TextCapitalization.words,
                                autofillHints: const [AutofillHints.name],
                                textInputAction: TextInputAction.next,
                                decoration: fieldDecoration('ex. Awa Koné'),
                              ),
                              const SizedBox(height: 14),
                            ],
                            const FieldLabel('E-mail'),
                            TextField(
                              controller: _email,
                              style: ts(15),
                              keyboardType: TextInputType.emailAddress,
                              autocorrect: false,
                              autofillHints: const [AutofillHints.email],
                              textInputAction: TextInputAction.next,
                              decoration: fieldDecoration('ex. awa@exemple.ci'),
                            ),
                            const SizedBox(height: 14),
                            const FieldLabel('Mot de passe'),
                            TextField(
                              controller: _pw,
                              style: ts(15),
                              obscureText: !_showPw,
                              autofillHints: [_signUp ? AutofillHints.newPassword : AutofillHints.password],
                              onSubmitted: (_) => _submit(),
                              decoration: fieldDecoration(
                                _signUp ? 'Au moins 6 caractères' : 'Votre mot de passe',
                                suffix: IconButton(
                                  tooltip: _showPw ? 'Masquer le mot de passe' : 'Afficher le mot de passe',
                                  onPressed: () => setState(() => _showPw = !_showPw),
                                  icon: const AppIcon(AppIcons.eye, size: 20, color: AppColors.muted),
                                ),
                              ),
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                _error!,
                                style: ts(12, weight: FontWeight.w600, color: AppColors.negative),
                              ),
                            ],
                            if (_signUp)
                              const SizedBox(height: 18)
                            else
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _busy ? null : _forgot,
                                  style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 4)),
                                  child: Text(
                                    'Mot de passe oublié ?',
                                    style: ts(13, weight: FontWeight.w600, color: AppColors.teal),
                                  ),
                                ),
                              ),
                            if (!_signUp) const SizedBox(height: 4),
                            PrimaryButton(
                              label: _signUp ? 'Créer mon compte' : 'Se connecter',
                              leading: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white)) : null,
                              onTap: _busy ? null : _submit,
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                const Expanded(child: Divider(color: AppColors.divider)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  child: Text('ou', style: ts(12, color: AppColors.muted)),
                                ),
                                const Expanded(child: Divider(color: AppColors.divider)),
                              ],
                            ),
                            const SizedBox(height: 14),
                            PrimaryButton(
                              label: 'Continuer avec Google',
                              leading: SvgPicture.string(_googleLogo, width: 20, height: 20),
                              outlined: true,
                              fg: AppColors.navy,
                              onTap: _busy ? null : _google,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(_signUp ? 'Déjà un compte ? ' : 'Pas encore de compte ? ', style: ts(14, color: AppColors.slate)),
                        InkWell(
                          onTap: _busy ? null : _toggleMode,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              _signUp ? 'Se connecter' : 'Créer un compte',
                              style: ts(14, weight: FontWeight.w700, color: AppColors.teal),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(color: AppColors.tealSoft, borderRadius: BorderRadius.circular(16)),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppIcon(AppIcons.lock, size: 18, color: AppColors.tealInk),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Vos données sont chiffrées, sauvegardées et synchronisées entre vos appareils. L’app fonctionne aussi hors connexion.',
                              style: ts(12, color: AppColors.tealInk, height: 1.45),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Google "G" mark (brand colours, as required by Google's sign-in guidelines).
const _googleLogo =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">'
    '<path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/>'
    '<path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/>'
    '<path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"/>'
    '<path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/>'
    '</svg>';
