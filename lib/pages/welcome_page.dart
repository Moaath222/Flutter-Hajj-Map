import 'package:flutter/material.dart';

import '../models/app_language.dart';
import '../theme/app_theme.dart';
import '../widgets/onboarding_background.dart';
import 'sign_in_page.dart';

/// The first screen: a bilingual welcome with a language choice that sets the
/// language for the whole experience.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  void _choose(BuildContext context, AppLanguage language) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => SignInPage(language: language)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingBackground(
      child: Column(
        children: [
          const Spacer(flex: 3),
          const OnboardingEmblem(icon: Icons.mosque),
          const SizedBox(height: 30),
          const Text(
            'Welcome',
            style: TextStyle(
              color: Colors.white,
              fontSize: 42,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'أهلاً وسهلاً بكم',
            textDirection: TextDirection.rtl,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.95),
              fontSize: 27,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _pill('Choose your language  ·  اختر لغتك'),
          const Spacer(flex: 2),
          LanguageButton(
            flag: '🇬🇧',
            title: 'English',
            subtitle: 'Continue in English',
            onTap: () => _choose(context, AppLanguage.english),
          ),
          const SizedBox(height: 14),
          LanguageButton(
            flag: '🇸🇦',
            title: 'العربية',
            subtitle: 'المتابعة باللغة العربية',
            textDirection: TextDirection.rtl,
            onTap: () => _choose(context, AppLanguage.arabic),
          ),
          const Spacer(flex: 3),
        ],
      ),
    );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.85),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// A large, tappable language card used on the welcome screen.
class LanguageButton extends StatelessWidget {
  const LanguageButton({
    super.key,
    required this.flag,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.textDirection = TextDirection.ltr,
  });

  final String flag;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final TextDirection textDirection;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppRadii.button),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.button),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.button),
            boxShadow: AppShadows.floating,
            color: Colors.white,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Directionality(
              textDirection: textDirection,
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(flag, style: const TextStyle(fontSize: 26)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      textDirection == TextDirection.rtl
                          ? Icons.arrow_back
                          : Icons.arrow_forward,
                      size: 16,
                      color: Colors.white,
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
