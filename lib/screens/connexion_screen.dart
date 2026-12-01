import 'package:flutter/material.dart';

import '../app/icons.dart';
import '../app/router.dart';
import '../app/theme.dart';
import '../widgets/common.dart';

/// 6 · Connexion — authentification (spec 4, sécurité).
///
/// The form only checks that fields are filled: plug the Supabase/Firebase
/// auth call into [_signIn].
class ConnexionScreen extends StatefulWidget {
  const ConnexionScreen({super.key});

  @override
  State<ConnexionScreen> createState() => _ConnexionScreenState();
}

class _ConnexionScreenState extends State<ConnexionScreen> {
  final _id = TextEditingController();
  final _pw = TextEditingController();
  bool _showPw = false;
  String? _error;

  @override
  void dispose() {
    _id.dispose();
    _pw.dispose();
    super.dispose();
  }

  void _enter() => Navigator.of(context).pushReplacementNamed(Routes.home);

  void _signIn() {
    if (_id.text.trim().isEmpty || _pw.text.isEmpty) {
      setState(() => _error = 'Renseignez votre identifiant et votre mot de passe.');
      return;
    }
    _enter();
  }

  InputDecoration _decoration(String hint, {Widget? suffix}) => InputDecoration(
        hintText: hint,
        hintStyle: ts(15, color: const Color(0xFF7A8799)),
        filled: true,
        fillColor: AppColors.background,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        suffixIcon: suffix,
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.teal, width: 1.5)),
      );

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
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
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
                  Text('Mon Budget', textAlign: TextAlign.center, style: ts(28, weight: FontWeight.w800, letterSpacing: -0.5)),
                  const SizedBox(height: 6),
                  Text('Sachez à tout moment combien vous avez\ngagné, dépensé et ce qu’il vous reste.', textAlign: TextAlign.center, style: ts(14, color: AppColors.muted, height: 1.45)),
                  const SizedBox(height: 28),
                  AppCard(
                    radius: 24,
                    padding: const EdgeInsets.all(20),
                    child: AutofillGroup(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Text('E-mail ou numéro de téléphone', style: ts(13, weight: FontWeight.w600, color: AppColors.slate)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _id,
                          style: ts(15),
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.username],
                          textInputAction: TextInputAction.next,
                          decoration: _decoration('ex. +225 07 00 00 00 00'),
                        ),
                        const SizedBox(height: 14),
                        Text('Mot de passe', style: ts(13, weight: FontWeight.w600, color: AppColors.slate)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _pw,
                          style: ts(15),
                          obscureText: !_showPw,
                          autofillHints: const [AutofillHints.password],
                          onSubmitted: (_) => _signIn(),
                          decoration: _decoration(
                            'Votre mot de passe',
                            suffix: IconButton(
                              tooltip: _showPw ? 'Masquer le mot de passe' : 'Afficher le mot de passe',
                              onPressed: () => setState(() => _showPw = !_showPw),
                              icon: const AppIcon(AppIcons.eye, size: 20, color: AppColors.muted),
                            ),
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 8),
                          Text(_error!, style: ts(12, weight: FontWeight.w600, color: AppColors.negative)),
                        ],
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Un lien de réinitialisation vous sera envoyé.'))),
                            style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 4)),
                            child: Text('Mot de passe oublié ?', style: ts(13, weight: FontWeight.w600, color: AppColors.teal)),
                          ),
                        ),
                        const SizedBox(height: 4),
                        PrimaryButton(label: 'Se connecter', onTap: _signIn),
                        const SizedBox(height: 14),
                        Row(children: [
                          const Expanded(child: Divider(color: AppColors.divider)),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('ou', style: ts(12, color: AppColors.muted))),
                          const Expanded(child: Divider(color: AppColors.divider)),
                        ]),
                        const SizedBox(height: 14),
                        PrimaryButton(label: 'Déverrouiller avec l’empreinte', icon: AppIcons.fingerprint, outlined: true, fg: AppColors.navy, onTap: _enter),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    Text('Pas encore de compte ? ', style: ts(14, color: AppColors.slate)),
                    InkWell(
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Création de compte : à brancher sur l’authentification.'))),
                      child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('Créer un compte', style: ts(14, weight: FontWeight.w700, color: AppColors.teal))),
                    ),
                  ]),
                  const Spacer(),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(color: AppColors.tealSoft, borderRadius: BorderRadius.circular(16)),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const AppIcon(AppIcons.lock, size: 18, color: AppColors.tealInk),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text('Vos données sont chiffrées, sauvegardées et synchronisées entre vos appareils. L’app fonctionne aussi hors connexion.',
                            style: ts(12, color: AppColors.tealInk, height: 1.45)),
                      ),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
