import 'package:flutter/material.dart';

import '../models/app_language.dart';
import '../models/map_style.dart';
import '../theme/app_theme.dart';


/// The floating title pill at the top of the map, with a leading emblem and a
/// trailing menu button that opens the "go to any screen" sheet.
class MapTitleBar extends StatelessWidget {
  const MapTitleBar({super.key, this.onOpenMenu});

  final VoidCallback? onOpenMenu;

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        boxShadow: AppShadows.floating,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.mosque, color: AppColors.primary, size: 19),
          ),
          const SizedBox(width: 10),
          Text(
            lang.mapTitle,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
              letterSpacing: 0.2,
            ),
          ),
          if (onOpenMenu != null) ...[
            const SizedBox(width: 8),
            Material(
              color: AppColors.canvas,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onOpenMenu,
                child: const SizedBox(
                  width: 34,
                  height: 34,
                  child: Icon(Icons.menu_rounded,
                      size: 19, color: AppColors.ink),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A vertically grouped card of map control buttons, separated by hairlines
/// (Google-Maps style).
class MapControlGroup extends StatelessWidget {
  const MapControlGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        items.add(Container(
          height: 1,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          color: Colors.black.withValues(alpha: 0.07),
        ));
      }
      items.add(children[i]);
    }
    // Fixed width = button width, so the card stays compact on the side
    // instead of stretching across the screen.
    return SizedBox(
      width: 48,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppShadows.floating,
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: items),
      ),
    );
  }
}

/// A single control inside a [MapControlGroup].
class MapControlItem extends StatelessWidget {
  const MapControlItem({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.active = false,
    this.top = false,
    this.bottom = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool active;
  final bool top;
  final bool bottom;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.vertical(
      top: Radius.circular(top ? 16 : 0),
      bottom: Radius.circular(bottom ? 16 : 0),
    );
    return Tooltip(
      message: tooltip,
      child: Material(
        color: active ? AppColors.primary.withValues(alpha: 0.12) : Colors.white,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(
              icon,
              size: 23,
              color: active ? AppColors.primary : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// A standalone, filled circular control (used for the primary "recentre"
/// action).
class PrimaryControlButton extends StatelessWidget {
  const PrimaryControlButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: AppShadows.floating,
        ),
        child: Material(
          color: AppColors.primary,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 50,
              height: 50,
              child: Icon(icon, color: Colors.white, size: 24),
            ),
          ),
        ),
      ),
    );
  }
}

/// A single selectable basemap-style chip used in the bottom style switcher.
class StyleChip extends StatelessWidget {
  const StyleChip({
    super.key,
    required this.style,
    required this.selected,
    required this.onTap,
  });

  final MapStyle style;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                style.icon,
                size: 18,
                color: selected ? Colors.white : AppColors.muted,
              ),
              const SizedBox(width: 6),
              Text(
                style.displayLabel(lang),
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
