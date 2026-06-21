// Unit tests for the Mecca map's data model.
//
// The map view itself loads network tiles (via Dio), which leaves timers
// pending under the widget-test fake-async clock, so we validate the content
// that drives the UI rather than mounting the live map here.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:latlong2/latlong.dart';

import 'package:mecca_map/models/app_language.dart';
import 'package:mecca_map/models/car_type.dart';
import 'package:mecca_map/models/landmark.dart';
import 'package:mecca_map/models/map_style.dart';
import 'package:mecca_map/models/ride.dart';
import 'package:mecca_map/models/street_segment.dart';

void main() {
  test('the Kaaba is included and sits at its real-world coordinates', () {
    expect(meccaLandmarks.any((l) => l.point == kaaba), isTrue);
    expect(kaaba.latitude, closeTo(21.4225, 0.01));
    expect(kaaba.longitude, closeTo(39.8262, 0.01));
  });

  test('every landmark lies within the greater-Mecca bounds', () {
    for (final landmark in meccaLandmarks) {
      final p = landmark.point;
      final inside = p.latitude >= 21.20 &&
          p.latitude <= 21.60 &&
          p.longitude >= 39.65 &&
          p.longitude <= 40.10;
      expect(
        inside,
        isTrue,
        reason: '${landmark.name} is outside the map bounds',
      );
    }
  });

  test('map styles are well-formed and each has at least one tile source', () {
    expect(mapStyles, isNotEmpty);
    final ids = mapStyles.map((s) => s.id).toSet();
    expect(ids.length, mapStyles.length, reason: 'style ids must be unique');
    for (final style in mapStyles) {
      expect(style.layers, isNotEmpty);
      for (final source in style.layers) {
        expect(source.urlTemplate, contains('{z}'));
        expect(source.urlTemplate, contains('{x}'));
        expect(source.urlTemplate, contains('{y}'));
      }
    }
  });

  test('the streets cover all three statuses and trace real geometry', () {
    expect(meccaStreetSegments.length, greaterThanOrEqualTo(10));
    final statuses = meccaStreetSegments.map((s) => s.status).toSet();
    expect(statuses, StreetStatus.values.toSet());
    for (final segment in meccaStreetSegments) {
      // A drawable line needs at least two points, and the midpoint must
      // resolve to one of them.
      expect(segment.points.length, greaterThanOrEqualTo(2));
      expect(segment.points, contains(segment.midpoint));
      // Every point should sit within the greater-Mecca area (on the map,
      // not off in random space).
      for (final p in segment.points) {
        expect(p.latitude, inInclusiveRange(21.20, 21.60));
        expect(p.longitude, inInclusiveRange(39.65, 40.10));
      }
    }
  });

  test('scheduled streets flip status when their timer elapses', () {
    final scheduled =
        meccaStreetSegments.where((s) => s.hasSchedule).toList();
    expect(scheduled, isNotEmpty,
        reason: 'some streets must carry a scheduled change');
    // At least one checkpoint that fully closes, and one street that relaxes
    // (closed → checkpoint, or checkpoint → open).
    expect(
      scheduled.any((s) =>
          s.status == StreetStatus.checkpoint &&
          s.nextStatus == StreetStatus.closed),
      isTrue,
    );
    expect(
      scheduled.any((s) => s.nextStatus == StreetStatus.checkpoint ||
          s.nextStatus == StreetStatus.open),
      isTrue,
    );

    final epoch = DateTime(2026, 1, 1, 12);
    for (final s in scheduled) {
      final before = epoch.add(Duration(minutes: s.minutesUntilChange! - 1));
      final after = epoch.add(Duration(minutes: s.minutesUntilChange! + 1));
      expect(s.effectiveStatus(epoch, before), s.status);
      expect(s.effectiveStatus(epoch, after), s.nextStatus);
      expect(s.remainingUntilChange(epoch, before), isNotNull);
      expect(s.remainingUntilChange(epoch, after), isNull);
      // The explanation line localizes in both languages.
      expect(s.scheduleLine(AppLanguage.english, '5:00'), contains('5:00'));
      expect(s.scheduleLine(AppLanguage.arabic, '5:00'), contains('5:00'));
    }
  });

  test('street statuses carry the expected colour/icon semantics', () {
    expect(StreetStatus.open.icon, Icons.check);
    expect(StreetStatus.checkpoint.icon, Icons.local_police);
    expect(StreetStatus.closed.icon, Icons.close);
  });

  test('a ride is blue but adopts a street colour where it runs along it', () {
    // Start exactly on a green (open) street; finish away from any street.
    final openStreet = meccaStreetSegments
        .firstWhere((s) => s.status == StreetStatus.open);
    final origin = openStreet.points.first;
    const destination = LatLng(21.430, 39.840);
    final ride = Ride.build(
      origin: origin,
      destination: destination,
      streets: meccaStreetSegments,
    );

    final runs = ride.traveledRuns(1); // the full route
    expect(runs, isNotEmpty);
    // The route leaves the street network, so part of it must be plain blue.
    expect(runs.any((r) => r.color == rideBlue), isTrue);
    // And where it starts on the open street, it must be that street's colour.
    expect(runs.first.color, StreetStatus.open.color);
  });

  test('content localizes between English and Arabic', () {
    const en = AppLanguage.english;
    const ar = AppLanguage.arabic;
    expect(en.isArabic, isFalse);
    expect(ar.direction, TextDirection.rtl);

    final kaabaLandmark = meccaLandmarks.first;
    expect(kaabaLandmark.displayName(en), 'The Kaaba');
    expect(kaabaLandmark.displayName(ar), 'الكعبة المشرّفة');

    final street = meccaStreetSegments.first;
    expect(street.displayName(en), isNot(street.displayName(ar)));
    expect(StreetStatus.open.displayLabel(en), 'Open');
    expect(StreetStatus.open.displayLabel(ar), 'مفتوح');
  });

  test('there are three distinct car types, each with its own icon', () {
    expect(CarType.values.length, 3);
    final icons = CarType.values.map((c) => c.icon).toSet();
    expect(icons.length, 3, reason: 'each car type needs a distinct icon');
    expect(CarType.sedan.displayLabel(AppLanguage.english), 'Sedan');
    expect(CarType.busTruck.displayLabel(AppLanguage.arabic), isNotEmpty);
  });
}
