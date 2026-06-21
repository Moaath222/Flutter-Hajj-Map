# Mecca Map 🕋

A high-quality, interactive map of **Mecca (مكة المكرمة)** built with
[`flutter_map`](https://pub.dev/packages/flutter_map) and OpenStreetMap data.
It opens centred on the **Kaaba** and lets you explore the city's streets,
buildings and the holy sites of the Hajj.

## Features

- **Three high-quality basemaps** you can switch between live:
  - **Streets** — CARTO Voyager raster tiles (crisp roads & building footprints)
  - **Detailed** — classic OpenStreetMap rendering
  - **Satellite** — Esri World Imagery with a transparent roads/labels overlay,
    so every building and tent city in Mina/Arafat is visible as it really looks
- **Retina (`@2x`) tiles** on high-density displays for a sharp look
- **Curated landmarks** with tappable pins and info cards: the Kaaba,
  Masjid al-Haram, Abraj Al-Bait, Jabal al-Nour, Mina, the Jamarat, Muzdalifah,
  Mount Arafat and Masjid Aisha
- **Smooth animated camera** — zoom buttons and a one-tap "recentre on the Kaaba"
  control
- Camera constrained to the greater-Mecca area, with proper map attribution

## Running

```bash
flutter pub get
flutter run -d macos     # or: -d chrome, an Android/iOS device, etc.
```

> The map loads its tiles over the network, so an internet connection is
> required. macOS network-client and Android `INTERNET` permissions are already
> configured.

## Project layout

| File | Purpose |
| --- | --- |
| [lib/main.dart](lib/main.dart) | App + map page, controls, markers and info cards |
| [lib/map_styles.dart](lib/map_styles.dart) | The selectable basemap styles & tile sources |
| [lib/landmarks.dart](lib/landmarks.dart) | Curated Mecca landmarks and their coordinates |

## Attribution

Map data © OpenStreetMap contributors. Tiles © CARTO and Esri (and their data
providers) for the respective styles.
