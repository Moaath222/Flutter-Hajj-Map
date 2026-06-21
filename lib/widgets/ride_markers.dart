import 'package:flutter/material.dart';

import '../models/ride.dart';

/// The classic "blue dot" showing the user's own location, with a gentle pulse.
class MyLocationDot extends StatefulWidget {
  const MyLocationDot({super.key});

  @override
  State<MyLocationDot> createState() => _MyLocationDotState();
}

class _MyLocationDotState extends State<MyLocationDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 40,
        height: 40,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Expanding, fading pulse ring.
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = _controller.value;
                return Container(
                  width: 14 + t * 24,
                  height: 14 + t * 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: rideBlue.withValues(alpha: (1 - t) * 0.25),
                  ),
                );
              },
            ),
            Container(
              width: 17,
              height: 17,
              decoration: BoxDecoration(
                color: rideBlue,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x55000000),
                    blurRadius: 5,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The moving vehicle icon that drives along the route. The [icon] reflects the
/// car type the visitor chose (bus/truck, Land Cruiser-size, or sedan).
class CarMarker extends StatelessWidget {
  const CarMarker({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: rideBlue,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}
