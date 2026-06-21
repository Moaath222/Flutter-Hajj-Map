import 'package:flutter/material.dart';

import '../models/landmark.dart';

/// A polished map pin for a [Landmark]. Shows a gradient circle with the
/// landmark's icon, a pointed triangle below, and an animated glow ring that
/// pulses in when the pin is selected.
class LandmarkPin extends StatefulWidget {
  const LandmarkPin({
    super.key,
    required this.landmark,
    required this.selected,
    required this.onTap,
  });

  final Landmark landmark;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<LandmarkPin> createState() => _LandmarkPinState();
}

class _LandmarkPinState extends State<LandmarkPin>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );

  @override
  void initState() {
    super.initState();
    if (widget.selected) _glow.value = 1;
  }

  @override
  void didUpdateWidget(LandmarkPin old) {
    super.didUpdateWidget(old);
    if (widget.selected != old.selected) {
      widget.selected ? _glow.forward() : _glow.reverse();
    }
  }

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.landmark.color;
    final light = Color.lerp(color, Colors.white, 0.32)!;
    final dark = Color.lerp(color, Colors.black, 0.28)!;

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _glow,
        builder: (context, _) {
          final t = _glow.value;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Pin head ─────────────────────────────────────────────────
              Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // Outer glow ring — grows in when selected.
                  if (t > 0.01)
                    Container(
                      width: 40 + t * 22,
                      height: 40 + t * 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color.withValues(alpha: 0.14 * t),
                        border: Border.all(
                          color: color.withValues(alpha: 0.28 * t),
                          width: 1.5,
                        ),
                      ),
                    ),
                  // Inner glow halo.
                  if (t > 0.01)
                    Container(
                      width: 40 + t * 8,
                      height: 40 + t * 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color.withValues(alpha: 0.08 * t),
                      ),
                    ),
                  // Scale up slightly when selected.
                  Transform.scale(
                    scale: 1.0 + t * 0.12,
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [light, color, dark],
                                stops: const [0.0, 0.5, 1.0],
                              ),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2.5 + t * 0.5,
                              ),
                              boxShadow: [
                                // Coloured ambient glow.
                                BoxShadow(
                                  color:
                                      color.withValues(alpha: 0.40 + t * 0.25),
                                  blurRadius: 8 + t * 10,
                                  spreadRadius: t * 3,
                                  offset: const Offset(0, 2),
                                ),
                                // Hard drop shadow.
                                const BoxShadow(
                                  color: Color(0x44000000),
                                  blurRadius: 5,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Icon(
                              widget.landmark.icon,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          // Gold star badge marking a Ḥajj-rite site.
                          if (widget.landmark.hajjEssential)
                            const Positioned(
                              top: -3,
                              right: -3,
                              child: _HajjStarBadge(),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              // ── Triangle pointer ─────────────────────────────────────────
              Transform.translate(
                offset: const Offset(0, -4),
                child: CustomPaint(
                  size: const Size(14, 9),
                  painter: _TrianglePainter(color),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The small gold star pinned to the corner of Ḥajj-rite landmarks.
class _HajjStarBadge extends StatelessWidget {
  const _HajjStarBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: const BoxDecoration(
        color: Color(0xFFC9A227),
        shape: BoxShape.circle,
        border: Border.fromBorderSide(
          BorderSide(color: Colors.white, width: 1.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x44000000),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: const Icon(Icons.star_rounded, color: Colors.white, size: 10),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  _TrianglePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Soft shadow beneath the triangle.
    canvas.drawPath(
      Path()
        ..moveTo(2, 1)
        ..lineTo(size.width - 2, 1)
        ..lineTo(size.width / 2, size.height + 1)
        ..close(),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
    // Solid fill.
    canvas.drawPath(
      Path()
        ..moveTo(1, 0)
        ..lineTo(size.width - 1, 0)
        ..lineTo(size.width / 2, size.height)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_TrianglePainter old) => old.color != color;
}
