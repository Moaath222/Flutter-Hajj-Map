import 'package:flutter/material.dart';

import '../models/app_language.dart';
import '../theme/app_theme.dart';
import '../widgets/onboarding_background.dart';
import 'car_selection_page.dart';

/// Second screen: sign in as a visitor (no account needed).
class SignInPage extends StatelessWidget {
  const SignInPage({super.key, required this.language});

  final AppLanguage language;

  void _continue(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CarSelectionPage(language: language),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: language.direction,
      child: OnboardingBackground(
        onBack: () => Navigator.of(context).pop(),
        child: Column(
          children: [
            const Spacer(flex: 3),
            const OnboardingEmblem(icon: Icons.person_outline),
            const SizedBox(height: 30),
            Text(
              language.signInHeading,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              language.signInSubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.82),
                fontSize: 15,
                height: 1.4,
              ),
            ),
            const Spacer(flex: 2),
            _VisitorButton(
              label: language.signInAsVisitor,
              onTap: () => _continue(context),
            ),
            const SizedBox(height: 12),
            Text(
              language.isArabic
                  ? 'لا حاجة لإنشاء حساب'
                  : 'No account required',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 12.5,
              ),
            ),
            const Spacer(flex: 3),
          ],
        ),
      ),
    );
  }
}

class _VisitorButton extends StatelessWidget {
  const _VisitorButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadii.button),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.button),
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadii.button),
              boxShadow: AppShadows.floating,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.login_rounded,
                      color: AppColors.primary, size: 22),
                  const SizedBox(width: 10),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
