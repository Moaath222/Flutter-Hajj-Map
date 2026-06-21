import 'package:flutter/material.dart';

import 'app_language.dart';

/// The kind of vehicle the visitor picks — decides which icon drives along the
/// route on the map.
enum CarType {
  busTruck(
    enLabel: 'Bus / Truck',
    arLabel: 'حافلات / شاحنات',
    enHint: 'Large vehicles',
    arHint: 'المركبات الكبيرة',
    icon: Icons.directions_bus,
  ),
  landCruiser(
    enLabel: 'Land Cruiser-size',
    arLabel: 'بحجم لاندكروزر',
    enHint: 'SUVs & 4x4s',
    arHint: 'الدفع الرباعي',
    icon: Icons.airport_shuttle,
  ),
  sedan(
    enLabel: 'Sedan',
    arLabel: 'سيارات سيدان',
    enHint: 'Regular cars',
    arHint: 'السيارات العادية',
    icon: Icons.directions_car,
  );

  const CarType({
    required this.enLabel,
    required this.arLabel,
    required this.enHint,
    required this.arHint,
    required this.icon,
  });

  final String enLabel;
  final String arLabel;
  final String enHint;
  final String arHint;
  final IconData icon;

  String displayLabel(AppLanguage l) => l.isArabic ? arLabel : enLabel;
  String displayHint(AppLanguage l) => l.isArabic ? arHint : enHint;
}
