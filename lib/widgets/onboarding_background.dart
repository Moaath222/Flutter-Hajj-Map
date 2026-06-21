import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The shared, premium green backdrop used by the welcome, sign-in and
/// car-selection screens: a layered gradient with a soft top highlight and
/// faint decorative rings.
class OnboardingBackground extends StatelessWidget {
  const OnboardingBackground({super.key, required this.child, this.onBack});

  final Widget child;

  /// When provided, a back button is shown in the top-start corner.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppColors.onboardingGradient,
          ),
        ),
        child: Stack(
          children: [
            // Soft radial highlight near the top.
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, -0.7),
                    radius: 1.1,
                    colors: [Color(0x26FFFFFF), Color(0x00FFFFFF)],
                  ),
                ),
              ),
            ),
            Positioned(top: -110, right: -80, child: _ring(260)),
            Positioned(bottom: -90, left: -70, child: _ring(220)),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: child,
              ),
            ),
            if (onBack != null)
              SafeArea(
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4, left: 4),
                    child: _BackButton(onTap: onBack!),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _ring(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 28),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final back = Directionality.of(context) == TextDirection.rtl
        ? Icons.arrow_forward
        : Icons.arrow_back;
    return Material(
      color: Colors.white.withValues(alpha: 0.16),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(back, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}

/// A circular, frosted emblem holding an icon, with a thin accent ring — used
/// at the top of the onboarding screens.
class OnboardingEmblem extends StatelessWidget {
  const OnboardingEmblem({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 116,
      height: 116,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        shape: BoxShape.circle,
        border:
            Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Center(child: Icon(icon, color: Colors.white, size: 56)),
    );
  }
}
