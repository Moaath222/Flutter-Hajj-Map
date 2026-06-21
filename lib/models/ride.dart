import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'street_segment.dart';

/// The blue colour used for a normal stretch of the car's route.
const Color rideBlue = Color(0xFF2D7FF9);

/// How close (in metres) the route must run to a status street before it
/// "snaps" to that street's colour.
const double _snapMetres = 28;

/// A run of consecutive route points that share one colour, ready to draw as a
/// single polyline.
class ColoredRun {
  const ColoredRun(this.color, this.points);
  final Color color;
  final List<LatLng> points;
}

/// A planned drive from [origin] to [destination].
///
/// The straight path is sampled into many small steps. Each step is coloured
/// [rideBlue] by default, but turns green / yellow / red where it runs along an
/// open / checkpoint / closed street — so the blue line changes to the street's
/// colour exactly where the car drives over it.
class Ride {
  Ride._(this.points, this._segColors, this._cumDist);

  final List<LatLng> points;

  /// Colour of segment i, i.e. the leg from points[i] to points[i+1].
  final List<Color> _segColors;

  /// Cumulative distance (metres) from the start at each point.
  final List<double> _cumDist;

  double get totalDistance => _cumDist.last;

  factory Ride.build({
    required LatLng origin,
    required LatLng destination,
    required List<StreetSegment> streets,
    Color Function(StreetSegment street)? colorOf,
  }) {
    // Default to the street's base status colour; callers can pass the live,
    // schedule-aware colour instead.
    final streetColor = colorOf ?? (s) => s.status.color;
    // Reference latitude for the local metre projection (area is tiny).
    final refLat = (origin.latitude + destination.latitude) / 2;
    final mPerLat = 111320.0;
    final mPerLon = 111320.0 * math.cos(refLat * math.pi / 180);

    final straight = _haversine(origin, destination);
    // One sample roughly every 8 m, clamped to a sane range.
    final steps = (straight / 8).round().clamp(24, 400);

    final pts = <LatLng>[
      for (var i = 0; i <= steps; i++)
        LatLng(
          origin.latitude +
              (destination.latitude - origin.latitude) * i / steps,
          origin.longitude +
              (destination.longitude - origin.longitude) * i / steps,
        ),
    ];

    // Distance from a lat/lng to a street polyline, in metres.
    double distToStreet(LatLng p, StreetSegment s) {
      var best = double.infinity;
      for (var i = 0; i < s.points.length - 1; i++) {
        final d = _pointToSegmentMetres(
          p,
          s.points[i],
          s.points[i + 1],
          mPerLat,
          mPerLon,
        );
        if (d < best) best = d;
      }
      return best;
    }

    final segColors = <Color>[];
    final cumDist = <double>[0];
    for (var i = 0; i < pts.length - 1; i++) {
      cumDist.add(cumDist.last + _haversine(pts[i], pts[i + 1]));

      // Colour this leg by the nearest street within the snap distance.
      final mid = LatLng(
        (pts[i].latitude + pts[i + 1].latitude) / 2,
        (pts[i].longitude + pts[i + 1].longitude) / 2,
      );
      Color color = rideBlue;
      var nearest = _snapMetres;
      for (final street in streets) {
        final d = distToStreet(mid, street);
        if (d < nearest) {
          nearest = d;
          color = streetColor(street);
        }
      }
      segColors.add(color);
    }

    return Ride._(pts, segColors, cumDist);
  }

  /// Point on the route at travelled fraction [t] (0..1).
  LatLng positionAt(double t) => _pointAtDistance(t.clamp(0, 1) * totalDistance);

  /// Compass bearing (degrees) of travel at fraction [t].
  double bearingAt(double t) {
    final i = _segmentIndexAt(t.clamp(0, 1) * totalDistance);
    return _bearing(points[i], points[i + 1]);
  }

  /// Coloured runs for the part already driven (start → car).
  List<ColoredRun> traveledRuns(double t) {
    final d = t.clamp(0, 1) * totalDistance;
    if (d <= 0) return const [];
    final k = _segmentIndexAt(d);
    final car = _pointAtDistance(d);
    final pts = <LatLng>[...points.sublist(0, k + 1), car];
    final cols = _segColors.sublist(0, k + 1);
    return _toRuns(pts, cols);
  }

  /// Coloured (faint, when drawn) runs for the part still ahead (car → end).
  List<ColoredRun> remainingRuns(double t) {
    final d = t.clamp(0, 1) * totalDistance;
    if (d >= totalDistance) return const [];
    final k = _segmentIndexAt(d);
    final car = _pointAtDistance(d);
    final pts = <LatLng>[car, ...points.sublist(k + 1)];
    final cols = _segColors.sublist(k);
    return _toRuns(pts, cols);
  }

  // ---- internals ------------------------------------------------------------

  int _segmentIndexAt(double d) {
    for (var i = 0; i < _cumDist.length - 1; i++) {
      if (d <= _cumDist[i + 1]) return i;
    }
    return points.length - 2;
  }

  LatLng _pointAtDistance(double d) {
    if (d <= 0) return points.first;
    if (d >= totalDistance) return points.last;
    final i = _segmentIndexAt(d);
    final segLen = _cumDist[i + 1] - _cumDist[i];
    final f = segLen == 0 ? 0.0 : (d - _cumDist[i]) / segLen;
    return LatLng(
      points[i].latitude + (points[i + 1].latitude - points[i].latitude) * f,
      points[i].longitude +
          (points[i + 1].longitude - points[i].longitude) * f,
    );
  }

  /// Groups a point/colour list into runs of a single colour.
  static List<ColoredRun> _toRuns(List<LatLng> pts, List<Color> cols) {
    if (pts.length < 2) return const [];
    final runs = <ColoredRun>[];
    var color = cols[0];
    var run = <LatLng>[pts[0], pts[1]];
    for (var i = 1; i < cols.length; i++) {
      if (cols[i] == color) {
        run.add(pts[i + 1]);
      } else {
        runs.add(ColoredRun(color, run));
        color = cols[i];
        run = <LatLng>[pts[i], pts[i + 1]];
      }
    }
    runs.add(ColoredRun(color, run));
    return runs;
  }

  static double _haversine(LatLng a, LatLng b) {
    const r = 6371000.0;
    final dLat = (b.latitude - a.latitude) * math.pi / 180;
    final dLon = (b.longitude - a.longitude) * math.pi / 180;
    final la1 = a.latitude * math.pi / 180;
    final la2 = b.latitude * math.pi / 180;
    final h = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(la1) * math.cos(la2) * math.sin(dLon / 2) * math.sin(dLon / 2);
    return 2 * r * math.asin(math.min(1, math.sqrt(h)));
  }

  static double _bearing(LatLng a, LatLng b) {
    final la1 = a.latitude * math.pi / 180;
    final la2 = b.latitude * math.pi / 180;
    final dLon = (b.longitude - a.longitude) * math.pi / 180;
    final y = math.sin(dLon) * math.cos(la2);
    final x = math.cos(la1) * math.sin(la2) -
        math.sin(la1) * math.cos(la2) * math.cos(dLon);
    return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
  }

  /// Distance (metres) from point [p] to segment [a]-[b] via a local planar
  /// projection that is accurate over the small area of the map.
  static double _pointToSegmentMetres(
    LatLng p,
    LatLng a,
    LatLng b,
    double mPerLat,
    double mPerLon,
  ) {
    final px = p.longitude * mPerLon, py = p.latitude * mPerLat;
    final ax = a.longitude * mPerLon, ay = a.latitude * mPerLat;
    final bx = b.longitude * mPerLon, by = b.latitude * mPerLat;
    final dx = bx - ax, dy = by - ay;
    final lenSq = dx * dx + dy * dy;
    var t = lenSq == 0 ? 0.0 : ((px - ax) * dx + (py - ay) * dy) / lenSq;
    t = t.clamp(0.0, 1.0);
    final cx = ax + t * dx, cy = ay + t * dy;
    return math.sqrt((px - cx) * (px - cx) + (py - cy) * (py - cy));
  }
}
