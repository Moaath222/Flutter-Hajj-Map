import 'package:flutter/material.dart';

import '../models/app_language.dart';
import '../models/car_type.dart';
import '../theme/app_theme.dart';
import '../widgets/onboarding_background.dart';
import 'mecca_map_page.dart';

/// Third screen: "What is your car?" — the chosen vehicle becomes the moving
/// icon on the map.
class CarSelectionPage extends StatelessWidget {
  const CarSelectionPage({super.key, required this.language});

  final AppLanguage language;

  void _open(BuildContext context, CarType car) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MeccaMapPage(language: language, carType: car),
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
            const Spacer(flex: 2),
            const OnboardingEmblem(icon: Icons.directions_car_filled),
            const SizedBox(height: 26),
            Text(
              language.carQuestion,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              language.carSubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.82),
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const Spacer(flex: 2),
            for (final car in CarType.values) ...[
              _CarOption(
                car: car,
                language: language,
                onTap: () => _open(context, car),
              ),
              const SizedBox(height: 14),
            ],
            const Spacer(flex: 2),
          ],
        ),
      ),
    );
  }
}

class _CarOption extends StatelessWidget {
  const _CarOption({
    required this.car,
    required this.language,
    required this.onTap,
  });

  final CarType car;
  final AppLanguage language;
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primary.withValues(alpha: 0.16),
                          AppColors.primary.withValues(alpha: 0.06),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(car.icon, color: AppColors.primary, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          car.displayLabel(language),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          car.displayHint(language),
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
                      language.isArabic ? Icons.arrow_back : Icons.arrow_forward,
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
