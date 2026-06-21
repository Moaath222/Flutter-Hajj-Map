import 'package:flutter/material.dart';

import '../models/app_language.dart';
import '../models/landmark.dart';
import '../theme/app_theme.dart';

/// The bottom info card shown when a landmark pin is tapped.
class LandmarkCard extends StatelessWidget {
  const LandmarkCard({
    super.key,
    required this.landmark,
    required this.onClose,
  });

  final Landmark landmark;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 22),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            builder: (context, t, child) => Opacity(
              opacity: t,
              child: Transform.translate(
                offset: Offset(0, (1 - t) * 28),
                child: child,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadii.card),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Coloured header strip ───────────────────────────────
                  _CardHeader(landmark: landmark, lang: lang, onClose: onClose),
                  // ── Body ─────────────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category + Ḥajj-rite badges.
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _CategoryBadge(landmark: landmark, lang: lang),
                            if (landmark.hajjEssential)
                              _HajjRiteBadge(lang: lang),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Description text.
                        Text(
                          landmark.displayDescription(lang),
                          style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.5,
                            color: Color(0xFF44504B),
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
    );
  }
}

/// Coloured top section: drag handle, icon, name, close button.
class _CardHeader extends StatelessWidget {
  const _CardHeader({
    required this.landmark,
    required this.lang,
    required this.onClose,
  });

  final Landmark landmark;
  final AppLanguage lang;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final color = landmark.color;
    final light = Color.lerp(color, Colors.white, 0.88)!;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [light, Colors.white],
        ),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.card),
        ),
      ),
      child: Column(
        children: [
          // Drag handle.
          Container(
            width: 38,
            height: 4,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icon badge.
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(color, Colors.white, 0.20)!,
                      color,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(landmark.icon, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              // Name block.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      landmark.displayName(lang),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      landmark.secondaryName(lang),
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.muted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              _CloseButton(onTap: onClose, color: color),
            ],
          ),
        ],
      ),
    );
  }
}

/// A small coloured pill showing the landmark category.
class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.landmark, required this.lang});

  final Landmark landmark;
  final AppLanguage lang;

  @override
  Widget build(BuildContext context) {
    final cat = landmark.category;
    final color = cat.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.22), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(cat.icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            cat.displayLabel(lang),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// A gold pill marking the places where an actual rite of Ḥajj is performed.
class _HajjRiteBadge extends StatelessWidget {
  const _HajjRiteBadge({required this.lang});

  final AppLanguage lang;

  static const _gold = Color(0xFFC9A227);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _gold.withValues(alpha: 0.18),
            _gold.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _gold.withValues(alpha: 0.45), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 13, color: _gold),
          const SizedBox(width: 5),
          Text(
            lang.hajjRite,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF8A6D1A),
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap, required this.color});
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.10),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(Icons.close_rounded, size: 19, color: color),
        ),
      ),
    );
  }
}
