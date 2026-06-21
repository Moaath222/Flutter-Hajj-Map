import 'package:flutter/material.dart';

import '../models/app_language.dart';
import '../models/street_segment.dart';
import '../theme/app_theme.dart';

/// A compact coloured status icon placed on a street's midpoint
/// (green check = open, police = checkpoint, red X = closed). Tap it to see the
/// street name and status. Kept small so dozens of streets stay uncluttered.
/// Streets with a scheduled status change also show a live countdown pill.
class StreetStatusBadge extends StatelessWidget {
  const StreetStatusBadge({
    super.key,
    required this.segment,
    this.statusOverride,
    this.countdown,
    this.onTap,
  });

  final StreetSegment segment;

  /// The status to display (the live, schedule-aware one); falls back to the
  /// segment's base status.
  final StreetStatus? statusOverride;

  /// Pre-formatted time remaining (e.g. "17:32") until the scheduled change.
  final String? countdown;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final status = statusOverride ?? segment.status;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: status.color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x55000000),
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Icon(status.icon, color: Colors.white, size: 14),
          ),
          if (countdown != null) ...[
            const SizedBox(height: 3),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xE61F2933),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: (segment.nextStatus ?? status)
                      .color
                      .withValues(alpha: 0.9),
                  width: 1.2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x44000000),
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.timer_outlined,
                      color: Colors.white, size: 10),
                  const SizedBox(width: 3),
                  Text(
                    countdown!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A small legend explaining the three street-status colours.
class StreetStatusLegend extends StatelessWidget {
  const StreetStatusLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 11, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            lang.legendTitle,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          for (final status in StreetStatus.values) ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 19,
                  height: 19,
                  decoration: BoxDecoration(
                    color: status.color,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(status.icon, color: Colors.white, size: 12),
                ),
                const SizedBox(width: 8),
                Text(
                  status.displayLabel(lang),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            if (status != StreetStatus.values.last) const SizedBox(height: 7),
          ],
        ],
      ),
    );
  }
}
