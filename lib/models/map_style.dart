import 'package:flutter/material.dart';

import 'app_language.dart';

/// A selectable basemap style. Each style is one or more stacked raster
/// tile sources (e.g. a satellite layer plus a labels overlay).
class MapStyle {
  const MapStyle({
    required this.id,
    required this.label,
    required this.arabicLabel,
    required this.icon,
    required this.layers,
    this.dark = false,
  });

  final String id;
  final String label;
  final String arabicLabel;
  final IconData icon;

  String displayLabel(AppLanguage lang) =>
      lang.isArabic ? arabicLabel : label;

  /// Bottom-to-top stack of tile layers that make up this style.
  final List<TileSource> layers;

  /// Whether UI controls should use a light-on-dark treatment for this style.
  final bool dark;
}

/// A single raster tile source within a [MapStyle].
class TileSource {
  const TileSource({
    required this.urlTemplate,
    this.subdomains = const <String>[],
    this.maxNativeZoom = 19,
    this.supportsRetina = false,
    this.attribution,
  });

  final String urlTemplate;
  final List<String> subdomains;
  final int maxNativeZoom;

  /// Whether the source exposes an `{r}` retina (`@2x`) variant.
  final bool supportsRetina;
  final String? attribution;
}

const _osmAttribution = '© OpenStreetMap contributors';
const _cartoAttribution = '© OpenStreetMap contributors © CARTO';
const _esriAttribution = 'Esri, Maxar, Earthstar Geographics';

/// The high-quality basemaps offered in the style switcher.
const List<MapStyle> mapStyles = <MapStyle>[
  // Clean, detailed street map that renders building footprints and street
  // names well at the high zoom levels used around the Great Mosque.
  MapStyle(
    id: 'voyager',
    label: 'Streets',
    arabicLabel: 'الشوارع',
    icon: Icons.map_outlined,
    layers: <TileSource>[
      TileSource(
        urlTemplate:
            'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
        subdomains: <String>['a', 'b', 'c', 'd'],
        maxNativeZoom: 20,
        supportsRetina: true,
        attribution: _cartoAttribution,
      ),
    ],
  ),

  // Canonical OpenStreetMap rendering — dense streets and building outlines.
  MapStyle(
    id: 'osm',
    label: 'Detailed',
    arabicLabel: 'تفصيلي',
    icon: Icons.layers_outlined,
    layers: <TileSource>[
      TileSource(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        maxNativeZoom: 19,
        attribution: _osmAttribution,
      ),
    ],
  ),

  // Satellite imagery so every building, road and tent city is visible as it
  // really looks, with a transparent labels/roads overlay on top.
  MapStyle(
    id: 'satellite',
    label: 'Satellite',
    arabicLabel: 'صوري',
    icon: Icons.satellite_alt_outlined,
    dark: true,
    layers: <TileSource>[
      TileSource(
        urlTemplate:
            'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
        maxNativeZoom: 19,
        attribution: _esriAttribution,
      ),
      TileSource(
        urlTemplate:
            'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Transportation/MapServer/tile/{z}/{y}/{x}',
        maxNativeZoom: 19,
      ),
    ],
  ),
];
