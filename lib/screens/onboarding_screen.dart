import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app/icons.dart';
import '../app/onboarding_art.dart';
import '../app/router.dart';
import '../app/theme.dart';
import '../data/onboarding_prefs.dart';
import '../l10n/l10n.dart';
import '../widgets/app_logo.dart';
import '../widgets/common.dart';

class _Step {
  const _Step({required this.title, required this.body, required this.art, required this.artLabel, this.offlineNote = false});
  final String title;
  final String body;
  final String art;
  final String artLabel;
  final bool offlineNote;
}

/// Number of onboarding pages.
const _stepCount = 4;

List<_Step> _stepsOf(AppLocalizations l) => [
  _Step(title: l.ob1Title, body: l.ob1Body, art: OnboardingArt.overview, artLabel: l.ob1Art),
  _Step(title: l.ob2Title, body: l.ob2Body, art: OnboardingArt.quickAdd(), artLabel: l.ob2Art, offlineNote: true),
  _Step(title: l.ob3Title, body: l.ob3Body, art: OnboardingArt.limits, artLabel: l.ob3Art),
  _Step(title: l.ob4Title, body: l.ob4Body, art: OnboardingArt.savings, artLabel: l.ob4Art),
];

/// Onboarding shown before the sign-in screen, on first launch only.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  bool get _last => _index == _stepCount - 1;

  void _go(int i) => _pages.animateToPage(i, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);

  /// Leaves the onboarding for the sign-in choice screen. « Créer mon compte
  /// gratuit » goes one step further, to the e-mail sign-up form (back returns
  /// to the choice screen, where Google is offered).
  void _finish({bool signUp = false}) {
    OnboardingPrefs.markSeen();
    final navigator = Navigator.of(context)..pushReplacementNamed(Routes.connexion);
    if (signUp) navigator.pushNamed(Routes.connexionEmail, arguments: true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final steps = _stepsOf(l);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 44,
                child: Row(
                  children: [
                    if (_index == 0) ...[
                      const AppLogo(size: 32),
                      const SizedBox(width: 10),
                      Text('Mon Budget', style: ts(16, weight: FontWeight.w800, color: AppColors.navy)),
                    ] else
                      SquareIconButton(icon: AppIcons.chevronLeft, label: l.previousStep, strokeWidth: 2, onTap: () => _go(_index - 1)),
                    const Spacer(),
                    if (!_last)
                      TextButton(
                        onPressed: _finish,
                        child: Text(l.skip, style: ts(14, weight: FontWeight.w600, color: AppColors.muted)),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  itemCount: steps.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => _StepPage(step: steps[i], number: i + 1),
                ),
              ),
              const SizedBox(height: 24),
              if (_last) ...[
                Center(child: _Dots(index: _index)),
                const SizedBox(height: 16),
                PrimaryButton(label: l.createFreeAccount, onTap: () => _finish(signUp: true)),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: _finish,
                  style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  child: Text(l.iHaveAccount, style: ts(15, weight: FontWeight.w700, color: AppColors.teal)),
                ),
              ] else
                Row(
                  children: [
                    _Dots(index: _index),
                    const Spacer(),
                    Material(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _go(_index + 1),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: SizedBox(
                            height: 52,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(l.next, style: ts(16, weight: FontWeight.w700, color: Colors.white)),
                                const SizedBox(width: 8),
                                const AppIcon('M5 12h14M13 6l6 6-6 6', size: 18, color: Colors.white, strokeWidth: 2),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepPage extends StatelessWidget {
  const _StepPage({required this.step, required this.number});

  final _Step step;
  final int number;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Semantics(
              label: step.artLabel,
              image: true,
              child: SvgPicture.string(step.art, fit: BoxFit.contain, excludeFromSemantics: true),
            ),
          ),
        ),
        if (step.offlineNote) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: AppColors.tealSoft, borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                const AppIcon(AppIcons.offline, size: 18, color: AppColors.tealInk),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l10n.offlineNote,
                    style: ts(12, color: AppColors.tealInk, height: 1.45),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.stepOfUpper(number, _stepCount), style: ts(12, weight: FontWeight.w700, color: AppColors.teal, letterSpacing: 0.6)),
              const SizedBox(height: 10),
              Text(step.title, style: ts(26, weight: FontWeight.w800, letterSpacing: -0.5, height: 1.2)),
              const SizedBox(height: 10),
              Text(step.body, style: ts(15, color: AppColors.slate, height: 1.5)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.stepOf(index + 1, _stepCount),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < _stepCount; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: EdgeInsets.only(right: i == _stepCount - 1 ? 0 : 6),
              width: i == index ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == index ? AppColors.navy : const Color(0xFFC9D2DE),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
        ],
      ),
    );
  }
}
