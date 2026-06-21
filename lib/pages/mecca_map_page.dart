import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:url_launcher/url_launcher.dart';

import '../models/app_language.dart';
import '../models/car_type.dart';
import '../models/landmark.dart';
import '../models/map_style.dart';
import '../models/ride.dart';
import '../models/street_segment.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';
import '../widgets/landmark_card.dart';
import '../widgets/landmark_pin.dart';
import '../widgets/map_controls.dart';
import '../widgets/ride_markers.dart';
import '../widgets/street_status_badge.dart';
import 'car_selection_page.dart';
import 'sign_in_page.dart';

/// The full-screen interactive map of Mecca.
class MeccaMapPage extends StatefulWidget {
  const MeccaMapPage({
    super.key,
    required this.language,
    required this.carType,
  });

  final AppLanguage language;
  final CarType carType;

  @override
  State<MeccaMapPage> createState() => _MeccaMapPageState();
}

class _MeccaMapPageState extends State<MeccaMapPage>
    with TickerProviderStateMixin {
  final MapController _mapController = MapController();

  static const double _minZoom = 11;
  static const double _maxZoom = 19;

  // Greater-Mecca bounds used to constrain the camera and validate GPS.
  static const LatLng _meccaSW = LatLng(21.20, 39.65);
  static const LatLng _meccaNE = LatLng(21.60, 40.10);

  // Default "you are here" until real GPS resolves: the south end of
  // Ibrahim Al-Khalil St (the green/open street), so a ride starts on green.
  static const LatLng _defaultLocation = LatLng(21.416548, 39.822924);

  MapStyle _style = mapStyles.first;
  Landmark? _selected;

  /// Where the user is — always shown, starts at a sensible Mecca point.
  LatLng _myLocation = _defaultLocation;

  /// The current ride and its animated progress (0..1), if one is active.
  Ride? _ride;
  LatLng? _destination;
  double _rideT = 0;
  AnimationController? _rideController;

  /// A tapped spot waiting for the user to confirm or cancel the ride.
  LatLng? _pendingDestination;

  /// When true, the next map tap places the user's location instead of riding.
  bool _placingLocation = false;

  /// When the map opened — scheduled street-status changes count from here.
  final DateTime _statusEpoch = DateTime.now();
  Timer? _statusTicker;

  AppLanguage get _lang => widget.language;

  @override
  void initState() {
    super.initState();
    _initLocation();
    // Tick every second so countdown pills update and streets flip status
    // (yellow → red, red → yellow…) the moment their timer runs out.
    if (meccaStreetSegments.any((s) => s.hasSchedule)) {
      _statusTicker = Timer.periodic(
        const Duration(seconds: 1),
        (_) => setState(() {}),
      );
    }
  }

  @override
  void dispose() {
    _statusTicker?.cancel();
    _rideController?.dispose();
    _mapController.dispose();
    super.dispose();
  }

  // ---- Live street status ---------------------------------------------------

  /// The schedule-aware status of [s] right now.
  StreetStatus _statusOf(StreetSegment s) =>
      s.effectiveStatus(_statusEpoch, DateTime.now());

  /// Formatted countdown to [s]'s scheduled change, or null when none/elapsed.
  String? _countdownOf(StreetSegment s) {
    final left = s.remainingUntilChange(_statusEpoch, DateTime.now());
    return left == null ? null : _fmtDuration(left);
  }

  static String _fmtDuration(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    if (d.inHours > 0) {
      return '${d.inHours}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
    }
    return '${d.inMinutes}:${two(d.inSeconds % 60)}';
  }

  // ---- Location -------------------------------------------------------------

  bool _withinMecca(LatLng p) =>
      p.latitude >= _meccaSW.latitude &&
      p.latitude <= _meccaNE.latitude &&
      p.longitude >= _meccaSW.longitude &&
      p.longitude <= _meccaNE.longitude;

  /// Silently try to adopt the real GPS location on startup.
  Future<void> _initLocation() async {
    final loc = await LocationService.currentLocation();
    if (loc != null && mounted && _withinMecca(loc)) {
      setState(() => _myLocation = loc);
    }
  }

  /// "Locate me" button: fetch GPS, recentre, and update the blue dot.
  Future<void> _locateMe() async {
    final loc = await LocationService.currentLocation();
    if (!mounted) return;
    if (loc == null) {
      _snack(_lang.locationUnavailable);
      _animateTo(_myLocation, 16);
      return;
    }
    if (!_withinMecca(loc)) {
      _snack(_lang.outsideMecca);
      _animateTo(_myLocation, 16);
      return;
    }
    setState(() => _myLocation = loc);
    _animateTo(loc, 16);
  }

  /// Toggles "place my location" mode (next tap sets the blue dot).
  void _togglePlacing() {
    setState(() => _placingLocation = !_placingLocation);
  }

  /// Moves the user's location to an arbitrary tapped/long-pressed point.
  void _setMyLocation(LatLng point) {
    _cancelRide();
    setState(() {
      _myLocation = point;
      _placingLocation = false;
    });
    _animateTo(point, _mapController.camera.zoom);
    _snack(_lang.locationUpdated);
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(message),
      ));
  }

  // ---- Camera helpers -------------------------------------------------------

  /// Smoothly animates the camera to [dest] / [zoom] over a short duration.
  void _animateTo(LatLng dest, double zoom) {
    final camera = _mapController.camera;
    final latTween =
        Tween<double>(begin: camera.center.latitude, end: dest.latitude);
    final lngTween =
        Tween<double>(begin: camera.center.longitude, end: dest.longitude);
    final zoomTween = Tween<double>(begin: camera.zoom, end: zoom);

    final controller = AnimationController(
      duration: const Duration(milliseconds: 650),
      vsync: this,
    );
    final animation =
        CurvedAnimation(parent: controller, curve: Curves.easeInOutCubic);

    controller.addListener(() {
      // Guard against ticks arriving after the page (and map controller) is
      // disposed, e.g. if the user navigates away mid-animation.
      if (!mounted) {
        controller.dispose();
        return;
      }
      _mapController.move(
        LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)),
        zoomTween.evaluate(animation),
      );
    });
    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        controller.dispose();
      }
    });
    controller.forward();
  }

  void _zoomBy(double delta) {
    final camera = _mapController.camera;
    final target = (camera.zoom + delta).clamp(_minZoom, _maxZoom);
    _animateTo(camera.center, target);
  }

  void _recenterOnKaaba() {
    setState(() => _selected = null);
    _cancelRide();
    _animateTo(kaaba, 17);
  }

  void _selectLandmark(Landmark landmark) {
    setState(() => _selected = landmark);
    _animateTo(landmark.point, landmark.point == kaaba ? 18 : 16);
  }

  // ---- Ride -----------------------------------------------------------------

  /// Tapping the map either places the user's location (in placing mode) or
  /// proposes that spot as a destination — the ride only starts once the
  /// user confirms it on the bottom sheet.
  void _onMapTap(LatLng point) {
    if (_placingLocation) {
      _setMyLocation(point);
      return;
    }
    if (_selected != null) {
      setState(() => _selected = null);
      return;
    }
    setState(() => _pendingDestination = point);
    _animateTo(point, _mapController.camera.zoom.clamp(15.0, _maxZoom));
  }

  /// "Start ride" on the confirmation sheet.
  void _confirmPendingRide() {
    final dest = _pendingDestination;
    if (dest == null) return;
    setState(() => _pendingDestination = null);
    _startRide(dest);
  }

  /// "Cancel" on the confirmation sheet (or tapping the pending pin).
  void _cancelPending() {
    setState(() => _pendingDestination = null);
  }

  void _startRide(LatLng destination) {
    _rideController?.dispose();

    final ride = Ride.build(
      origin: _myLocation,
      destination: destination,
      streets: meccaStreetSegments,
      // Snap to the live colour, so a checkpoint that just fully closed
      // paints the route red, not yellow.
      colorOf: (s) => _statusOf(s).color,
    );

    // Drive time scales with distance, kept within a pleasant range.
    final ms = (ride.totalDistance * 12).clamp(4000, 20000).round();
    final controller = AnimationController(
      duration: Duration(milliseconds: ms),
      vsync: this,
    );
    controller.addListener(() => setState(() => _rideT = controller.value));
    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        _snack(_lang.arrived);
      }
    });

    setState(() {
      _ride = ride;
      _destination = destination;
      _rideT = 0;
    });

    // Frame the whole route so the drive stays in view.
    _mapController.fitCamera(
      CameraFit.coordinates(
        coordinates: [_myLocation, destination],
        padding: const EdgeInsets.fromLTRB(60, 130, 60, 150),
        maxZoom: 17,
      ),
    );

    _rideController = controller;
    controller.forward();
  }

  void _cancelRide() {
    _rideController?.dispose();
    _rideController = null;
    setState(() {
      _ride = null;
      _destination = null;
      _pendingDestination = null;
      _rideT = 0;
    });
  }

  // ---- Build ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final retina = RetinaMode.isHighDensity(context);
    return Directionality(
      textDirection: _lang.direction,
      child: LanguageScope(
        language: _lang,
        child: Scaffold(
          body: Stack(
            children: [
              _buildMap(retina),
              _buildTopScrim(),
              _buildTopBar(),
              if (_placingLocation)
                _buildPlacingHint()
              else if (_ride != null)
                _buildRideBanner(),
              _buildLegend(),
              _buildSideControls(),
              if (_ride == null && _pendingDestination == null)
                _buildStyleSwitcher(),
              if (_pendingDestination != null) _buildDestinationSheet(),
              if (_selected != null)
                LandmarkCard(
                  landmark: _selected!,
                  onClose: () => setState(() => _selected = null),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMap(bool retina) {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: kaaba,
        initialZoom: 16,
        minZoom: _minZoom,
        maxZoom: _maxZoom,
        backgroundColor: const Color(0xFFE8E6E1),
        cameraConstraint: CameraConstraint.contain(
          bounds: LatLngBounds(_meccaSW, _meccaNE),
        ),
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
        onTap: (_, point) => _onMapTap(point),
        onLongPress: (_, point) => _setMyLocation(point),
      ),
      children: [
        // Stacked tile sources for the active style.
        for (final source in _style.layers)
          TileLayer(
            key: ValueKey('${_style.id}:${source.urlTemplate}'),
            urlTemplate: source.urlTemplate,
            subdomains: source.subdomains,
            userAgentPackageName: 'com.example.mecca_map',
            maxNativeZoom: source.maxNativeZoom,
            retinaMode: source.supportsRetina && retina,
            tileProvider: CancellableNetworkTileProvider(),
          ),
        _buildStreetLines(),
        if (_ride != null) _buildRideLines(),
        _buildStreetBadges(),
        _buildLandmarkMarkers(),
        _buildMyLocationMarker(),
        if (_destination != null || _pendingDestination != null)
          _buildDestinationMarker(),
        if (_ride != null) _buildCarMarker(),
        _buildAttribution(),
      ],
    );
  }

  /// Coloured status lines drawn along the streets, using the live
  /// (schedule-aware) status so lines flip colour when a timer runs out.
  PolylineLayer _buildStreetLines() {
    return PolylineLayer(
      polylines: [
        for (final segment in meccaStreetSegments)
          Polyline(
            points: segment.points,
            color: _statusOf(segment).color,
            strokeWidth: 6,
            borderColor: Colors.white.withValues(alpha: 0.85),
            borderStrokeWidth: 2,
          ),
      ],
    );
  }

  /// The car's route: a faint preview ahead, plus the driven trail. Both are
  /// blue, but turn green/yellow/red where the route runs along those streets.
  PolylineLayer _buildRideLines() {
    final ride = _ride!;
    return PolylineLayer(
      polylines: [
        for (final run in ride.remainingRuns(_rideT))
          Polyline(
            points: run.points,
            color: run.color.withValues(alpha: 0.35),
            strokeWidth: 5,
          ),
        for (final run in ride.traveledRuns(_rideT))
          Polyline(
            points: run.points,
            color: run.color,
            strokeWidth: 7,
            borderColor: Colors.white.withValues(alpha: 0.7),
            borderStrokeWidth: 1.5,
          ),
      ],
    );
  }

  /// The status icon at the middle of each street — plus a live countdown
  /// pill on streets with a scheduled status change.
  MarkerLayer _buildStreetBadges() {
    return MarkerLayer(
      alignment: Alignment.center,
      markers: [
        for (final segment in meccaStreetSegments) _streetMarker(segment),
      ],
    );
  }

  Marker _streetMarker(StreetSegment segment) {
    final countdown = _countdownOf(segment);
    return Marker(
      point: segment.midpoint,
      width: countdown != null ? 76 : 28,
      height: countdown != null ? 50 : 28,
      child: StreetStatusBadge(
        segment: segment,
        statusOverride: _statusOf(segment),
        countdown: countdown,
        onTap: () => _showStreetStatus(segment),
      ),
    );
  }

  void _showStreetStatus(StreetSegment segment) {
    final status = _statusOf(segment);
    final countdown = _countdownOf(segment);
    _animateTo(segment.midpoint, 16.5);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: status.color,
          content: Row(
            children: [
              Icon(status.icon, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${segment.displayName(_lang)} · ${status.displayLabel(_lang)}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    // Explain the scheduled change, e.g. "Fully closes in 17:32".
                    if (countdown != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Row(
                          children: [
                            const Icon(Icons.timer_outlined,
                                color: Colors.white, size: 14),
                            const SizedBox(width: 5),
                            Text(
                              segment.scheduleLine(_lang, countdown),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
  }

  MarkerLayer _buildLandmarkMarkers() {
    return MarkerLayer(
      markers: [
        for (final landmark in meccaLandmarks)
          Marker(
            point: landmark.point,
            width: 72,
            height: 72,
            alignment: Alignment.topCenter,
            child: LandmarkPin(
              landmark: landmark,
              selected: identical(landmark, _selected),
              onTap: () => _selectLandmark(landmark),
            ),
          ),
      ],
    );
  }

  MarkerLayer _buildMyLocationMarker() {
    return MarkerLayer(
      markers: [
        Marker(
          point: _myLocation,
          width: 40,
          height: 40,
          child: const MyLocationDot(),
        ),
      ],
    );
  }

  /// The drop pin marking the chosen (or proposed) ride destination.
  MarkerLayer _buildDestinationMarker() {
    final pending = _pendingDestination;
    return MarkerLayer(
      markers: [
        Marker(
          point: pending ?? _destination!,
          width: 44,
          height: 50,
          alignment: Alignment.topCenter,
          child: GestureDetector(
            onTap: pending != null ? _cancelPending : _cancelRide,
            child: _DestinationPin(
              color: pending != null
                  ? rideBlue
                  : Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }

  MarkerLayer _buildCarMarker() {
    return MarkerLayer(
      markers: [
        Marker(
          point: _ride!.positionAt(_rideT),
          width: 40,
          height: 40,
          child: CarMarker(icon: widget.carType.icon),
        ),
      ],
    );
  }

  Widget _buildAttribution() {
    return RichAttributionWidget(
      alignment: AttributionAlignment.bottomLeft,
      attributions: [
        for (final attribution in _style.layers
            .map((l) => l.attribution)
            .whereType<String>()
            .toSet())
          TextSourceAttribution(
            attribution,
            onTap: () => launchUrl(
              Uri.parse('https://www.openstreetmap.org/copyright'),
            ),
          ),
      ],
    );
  }

  // ---- Overlays -------------------------------------------------------------

  /// A soft gradient behind the status bar / title so the floating controls
  /// stay readable over bright satellite imagery.
  Widget _buildTopScrim() {
    return IgnorePointer(
      child: Container(
        height: 130,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x30000000), Color(0x00000000)],
          ),
        ),
      ),
    );
  }

  /// Google-Maps-style bottom sheet asking the user to confirm or cancel the
  /// tapped destination before the car starts driving.
  Widget _buildDestinationSheet() {
    final dest = _pendingDestination!;
    final metres = const Distance().as(LengthUnit.Meter, _myLocation, dest);
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 22),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            builder: (context, t, child) => Opacity(
              opacity: t,
              child: Transform.translate(
                offset: Offset(0, (1 - t) * 26),
                child: child,
              ),
            ),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 430),
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadii.card),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag handle.
                  Container(
                    width: 38,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color.lerp(rideBlue, Colors.white, 0.25)!,
                              rideBlue,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: rideBlue.withValues(alpha: 0.35),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.place,
                            color: Colors.white, size: 25),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _lang.confirmDestinationTitle,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${_lang.distance(metres)} · ${_lang.eta(metres)}',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _cancelPending,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            foregroundColor: AppColors.muted,
                            side: BorderSide(
                              color: Colors.black.withValues(alpha: 0.14),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            _lang.cancel,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: FilledButton.icon(
                          onPressed: _confirmPendingRide,
                          style: FilledButton.styleFrom(
                            backgroundColor: rideBlue,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.navigation_rounded, size: 19),
                          label: Text(
                            _lang.startRideAction,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: MapTitleBar(onOpenMenu: _openScreensMenu),
        ),
      ),
    );
  }

  /// "Go to any screen" menu — lets the user jump back to the welcome,
  /// sign-in or car-selection screens at any time.
  void _openScreensMenu() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Directionality(
        textDirection: _lang.direction,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Text(
                  _lang.goTo,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.translate),
                title: Text(_lang.menuWelcome),
                onTap: () {
                  Navigator.pop(sheetContext);
                  // Back to the very first screen (welcome / language).
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
              ),
              ListTile(
                leading: const Icon(Icons.login),
                title: Text(_lang.menuSignIn),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => SignInPage(language: _lang),
                  ));
                },
              ),
              ListTile(
                leading: const Icon(Icons.directions_car),
                title: Text(_lang.menuChooseCar),
                subtitle: Text(widget.carType.displayLabel(_lang)),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => CarSelectionPage(language: _lang),
                  ));
                },
              ),
              ListTile(
                leading: const Icon(Icons.map),
                title: Text(_lang.menuMap),
                trailing: const Icon(Icons.check, color: Color(0xFF1F6F43)),
                onTap: () => Navigator.pop(sheetContext),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  /// A banner shown while the user is choosing where to place their location.
  Widget _buildPlacingHint() {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 64),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppRadii.pill),
              boxShadow: AppShadows.floating,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.touch_app, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text(
                  _lang.setLocationHint,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRideBanner() {
    final remaining = _ride!.totalDistance * (1 - _rideT);
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 64),
          child: Container(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 6, 10),
            decoration: BoxDecoration(
              color: rideBlue,
              borderRadius: BorderRadius.circular(20),
              boxShadow: AppShadows.floating,
            ),
            child: IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(widget.carType.icon, color: Colors.white, size: 20),
                      const SizedBox(width: 9),
                      Text(
                        '${_lang.driving} · ${_lang.distance(remaining)} · '
                        '${_lang.eta(remaining)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 2),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.close_rounded,
                            color: Colors.white, size: 20),
                        tooltip: _lang.stopRide,
                        onPressed: _cancelRide,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Live progress along the route.
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: _rideT,
                      minHeight: 4,
                      backgroundColor: Colors.white.withValues(alpha: 0.25),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.white),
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

  Widget _buildLegend() {
    return const SafeArea(
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: Padding(
          padding: EdgeInsetsDirectional.only(start: 12, top: 120),
          child: StreetStatusLegend(),
        ),
      ),
    );
  }

  Widget _buildSideControls() {
    return SafeArea(
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(end: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MapControlGroup(
                children: [
                  MapControlItem(
                    icon: Icons.add,
                    tooltip: _lang.zoomIn,
                    onTap: () => _zoomBy(1),
                    top: true,
                  ),
                  MapControlItem(
                    icon: Icons.remove,
                    tooltip: _lang.zoomOut,
                    onTap: () => _zoomBy(-1),
                    bottom: true,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              MapControlGroup(
                children: [
                  MapControlItem(
                    icon: Icons.gps_fixed,
                    tooltip: _lang.myLocationTooltip,
                    onTap: _locateMe,
                    top: true,
                  ),
                  MapControlItem(
                    icon: Icons.edit_location_alt,
                    tooltip: _lang.setLocation,
                    active: _placingLocation,
                    onTap: _togglePlacing,
                    bottom: true,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              PrimaryControlButton(
                icon: Icons.my_location,
                tooltip: _lang.recenter,
                onTap: _recenterOnKaaba,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStyleSwitcher() {
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.only(bottom: _selected != null ? 196 : 24),
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadii.pill),
              boxShadow: AppShadows.floating,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final style in mapStyles)
                  StyleChip(
                    style: style,
                    selected: style.id == _style.id,
                    onTap: () => setState(() => _style = style),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A teardrop "destination" pin, shown at the chosen ride endpoint.
class _DestinationPin extends StatelessWidget {
  const _DestinationPin({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) => Transform.scale(
        scale: scale,
        alignment: Alignment.topCenter,
        child: child,
      ),
      child: Icon(
        Icons.location_on,
        color: color,
        size: 44,
        shadows: const [
          Shadow(color: Color(0x66000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
    );
  }
}
