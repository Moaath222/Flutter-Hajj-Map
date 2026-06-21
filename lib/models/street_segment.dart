import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'app_language.dart';

/// Live access status for a street, shown as a coloured line on the map.
enum StreetStatus {
  /// Traffic flows freely — drawn green with a check mark.
  open(
    label: 'Open',
    arabicLabel: 'مفتوح',
    color: Color(0xFF2BA45E),
    icon: Icons.check,
  ),

  /// A police checkpoint controls the street — drawn yellow with a police icon.
  checkpoint(
    label: 'Police checkpoint',
    arabicLabel: 'نقطة تفتيش',
    color: Color(0xFFF2A516),
    icon: Icons.local_police,
  ),

  /// The street is closed — drawn red with an X.
  closed(
    label: 'Closed',
    arabicLabel: 'مغلق',
    color: Color(0xFFE24A3B),
    icon: Icons.close,
  );

  const StreetStatus({
    required this.label,
    required this.arabicLabel,
    required this.color,
    required this.icon,
  });

  final String label;
  final String arabicLabel;
  final Color color;
  final IconData icon;

  String displayLabel(AppLanguage l) => l.isArabic ? arabicLabel : label;
}

/// A stretch of street near the centre of Mecca tagged with a live status.
class StreetSegment {
  const StreetSegment({
    required this.name,
    required this.arabicName,
    required this.status,
    required this.points,
    this.nextStatus,
    this.minutesUntilChange,
  });

  final String name;
  final String arabicName;
  final StreetStatus status;

  /// A scheduled status change: what this street becomes (e.g. a checkpoint
  /// that fully closes, or a closed street that reopens as a checkpoint)…
  final StreetStatus? nextStatus;

  /// …and how many minutes after the map is opened the change happens.
  final int? minutesUntilChange;

  bool get hasSchedule => nextStatus != null && minutesUntilChange != null;

  /// The status as of [now], given the [epoch] the schedule started counting
  /// from (when the map was opened). Before the deadline the base [status]
  /// applies; after it, [nextStatus].
  StreetStatus effectiveStatus(DateTime epoch, DateTime now) {
    if (!hasSchedule) return status;
    final deadline = epoch.add(Duration(minutes: minutesUntilChange!));
    return now.isBefore(deadline) ? status : nextStatus!;
  }

  /// Time left until the scheduled change, or null if none / already elapsed.
  Duration? remainingUntilChange(DateTime epoch, DateTime now) {
    if (!hasSchedule) return null;
    final left =
        epoch.add(Duration(minutes: minutesUntilChange!)).difference(now);
    return left.isNegative ? null : left;
  }

  /// A localized one-line explanation of the scheduled change,
  /// e.g. "Fully closes in 17:32" / "يُغلق كليًا بعد 17:32".
  String scheduleLine(AppLanguage l, String time) => switch (nextStatus!) {
        StreetStatus.closed =>
          l.isArabic ? 'يُغلق كليًا بعد $time' : 'Fully closes in $time',
        StreetStatus.checkpoint => l.isArabic
            ? 'يعود نقطة تفتيش بعد $time'
            : 'Returns to a checkpoint in $time',
        StreetStatus.open =>
          l.isArabic ? 'يُفتح مجددًا بعد $time' : 'Fully reopens in $time',
      };

  /// The polyline that traces the street along the map.
  final List<LatLng> points;

  /// A representative point (the middle of the line) for placing the badge.
  LatLng get midpoint => points[points.length ~/ 2];

  String displayName(AppLanguage l) => l.isArabic ? arabicName : name;
}

/// Real streets across central Mecca pulled from OpenStreetMap (Overpass).
/// Each street is the longest *connected* chain of its OSM ways — disconnected
/// pieces are never bridged, and tunnels are excluded so no line appears to
/// float over buildings or terrain. Geometry is kept to ~4 m fidelity so every
/// coloured line hugs the real road. Statuses are randomly assigned and
/// balanced evenly across the three states (seed 7).
const List<StreetSegment> meccaStreetSegments = <StreetSegment>[
  StreetSegment(
    name: 'Abdullah Arif Street',
    arabicName: 'عبدالله عريف',
    status: StreetStatus.closed,
    points: <LatLng>[
      LatLng(21.413865, 39.802934),
      LatLng(21.413052, 39.802098),
      LatLng(21.412201, 39.800945),
      LatLng(21.411826, 39.800572),
      LatLng(21.409149, 39.798723),
      LatLng(21.407736, 39.797595),
      LatLng(21.404086, 39.794144),
      LatLng(21.402873, 39.7929),
      LatLng(21.402637, 39.792543),
      LatLng(21.402492, 39.792175),
      LatLng(21.402315, 39.791302),
      LatLng(21.402304, 39.790805),
      LatLng(21.402534, 39.789811),
      LatLng(21.403122, 39.788894),
    ],
  ),
  StreetSegment(
    name: 'Abdullah Ibn Al Abbas St',
    arabicName: 'شارع عبدالله بن عباس',
    status: StreetStatus.open,
    points: <LatLng>[
      LatLng(21.376614, 39.794788),
      LatLng(21.383596, 39.795308),
      LatLng(21.384858, 39.7956),
      LatLng(21.386561, 39.796164),
      LatLng(21.3889, 39.796617),
      LatLng(21.392888, 39.797285),
      LatLng(21.395382, 39.79746),
      LatLng(21.395584, 39.797609),
    ],
  ),
  StreetSegment(
    name: 'Abu Bakr Al Siddiq Street',
    arabicName: 'شارع ابو بكر الصديق',
    status: StreetStatus.closed,
    points: <LatLng>[
      LatLng(21.417768, 39.860305),
      LatLng(21.418323, 39.86112),
      LatLng(21.418856, 39.862055),
      LatLng(21.420818, 39.864176),
      LatLng(21.420804, 39.864307),
      LatLng(21.419312, 39.864577),
      LatLng(21.418689, 39.863768),
    ],
  ),
  StreetSegment(
    name: 'Ajyad Street',
    arabicName: 'شارع أجياد',
    status: StreetStatus.open,
    points: <LatLng>[
      LatLng(21.385465, 39.826916),
      LatLng(21.386505, 39.826192),
      LatLng(21.387709, 39.825626),
      LatLng(21.388053, 39.825586),
      LatLng(21.390999, 39.825763),
      LatLng(21.39701, 39.825933),
      LatLng(21.397549, 39.826041),
      LatLng(21.397997, 39.82622),
      LatLng(21.39863, 39.826719),
      LatLng(21.398967, 39.827038),
      LatLng(21.399302, 39.827474),
      LatLng(21.399666, 39.828208),
      LatLng(21.400294, 39.830001),
      LatLng(21.40055, 39.830399),
      LatLng(21.400923, 39.830673),
      LatLng(21.40143, 39.830734),
      LatLng(21.405686, 39.830138),
      LatLng(21.410604, 39.829031),
      LatLng(21.410783, 39.829019),
      LatLng(21.411227, 39.829189),
      LatLng(21.411481, 39.829179),
      LatLng(21.411794, 39.829086),
      LatLng(21.412001, 39.828953),
      LatLng(21.412734, 39.828167),
      LatLng(21.415078, 39.827706),
      LatLng(21.415692, 39.827674),
      LatLng(21.417017, 39.828076),
      LatLng(21.41715, 39.828053),
      LatLng(21.420015, 39.826827),
      LatLng(21.420025, 39.826655),
      LatLng(21.41991, 39.826606),
      LatLng(21.41898, 39.827021),
      LatLng(21.418886, 39.827148),
    ],
  ),
  StreetSegment(
    name: 'Al Abtah Road',
    arabicName: 'الأبطح',
    status: StreetStatus.open,
    points: <LatLng>[
      LatLng(21.440586, 39.840787),
      LatLng(21.440683, 39.839482),
      LatLng(21.440977, 39.838945),
      LatLng(21.441446, 39.838511),
      LatLng(21.44159, 39.838225),
      LatLng(21.44189, 39.83619),
      LatLng(21.441799, 39.835716),
      LatLng(21.441483, 39.835162),
      LatLng(21.441226, 39.8349),
      LatLng(21.44021, 39.834261),
    ],
  ),
  StreetSegment(
    name: 'Al Hijra Street',
    arabicName: 'شارع الهجرة',
    status: StreetStatus.closed,
    points: <LatLng>[
      LatLng(21.401288, 39.820282),
      LatLng(21.402178, 39.819513),
      LatLng(21.402973, 39.819002),
      LatLng(21.404126, 39.818774),
      LatLng(21.4054, 39.818734),
      LatLng(21.405647, 39.818775),
      LatLng(21.405833, 39.81888),
      LatLng(21.40647, 39.820279),
      LatLng(21.406673, 39.820537),
      LatLng(21.407091, 39.82094),
      LatLng(21.408179, 39.821778),
      LatLng(21.408841, 39.822108),
      LatLng(21.411065, 39.82246),
    ],
  ),
  StreetSegment(
    name: 'Al Hujoon Street',
    arabicName: 'شارع الحجون',
    status: StreetStatus.open,
    points: <LatLng>[
      LatLng(21.439542, 39.790244),
      LatLng(21.439682, 39.79046),
      LatLng(21.439749, 39.79075),
      LatLng(21.44026, 39.801002),
      LatLng(21.440894, 39.803502),
      LatLng(21.441008, 39.804212),
      LatLng(21.441059, 39.806394),
      LatLng(21.44165, 39.81044),
      LatLng(21.44166, 39.810951),
      LatLng(21.441494, 39.811584),
      LatLng(21.441346, 39.811826),
      LatLng(21.440312, 39.81304),
      LatLng(21.440053, 39.813481),
      LatLng(21.439133, 39.817585),
      LatLng(21.438496, 39.820782),
      LatLng(21.43819, 39.821945),
      LatLng(21.43803, 39.822398),
      LatLng(21.437517, 39.823357),
      LatLng(21.436936, 39.824762),
      LatLng(21.436516, 39.826307),
      LatLng(21.43594, 39.827366),
    ],
  ),
  StreetSegment(
    name: 'Al Jawhara Street',
    arabicName: 'طريق الجوهرة',
    status: StreetStatus.closed,
    points: <LatLng>[
      LatLng(21.427942, 39.857802),
      LatLng(21.427398, 39.858688),
      LatLng(21.426955, 39.860025),
      LatLng(21.426366, 39.862247),
      LatLng(21.425894, 39.865894),
      LatLng(21.425396, 39.86728),
      LatLng(21.424633, 39.869115),
      LatLng(21.424402, 39.869536),
    ],
  ),
  StreetSegment(
    name: 'Al Jazair Street',
    arabicName: 'شارع الجزائر',
    status: StreetStatus.open,
    points: <LatLng>[
      LatLng(21.458587, 39.824602),
      LatLng(21.455556, 39.82375),
      LatLng(21.453834, 39.82318),
      LatLng(21.451676, 39.822764),
      LatLng(21.447785, 39.82142),
      LatLng(21.445592, 39.82076),
      LatLng(21.444963, 39.820476),
      LatLng(21.444457, 39.819712),
      LatLng(21.444208, 39.819533),
      LatLng(21.443236, 39.819414),
      LatLng(21.442118, 39.819158),
      LatLng(21.440864, 39.818639),
      LatLng(21.439255, 39.818146),
      LatLng(21.439163, 39.818073),
    ],
  ),
  StreetSegment(
    name: 'Al Madinah Al Munawarah Road',
    arabicName: 'طريق المدينة المنورة',
    status: StreetStatus.closed,
    nextStatus: StreetStatus.checkpoint,
    minutesUntilChange: 25,
    points: <LatLng>[
      LatLng(21.43324, 39.811361),
      LatLng(21.445539, 39.808951),
      LatLng(21.45116, 39.808606),
      LatLng(21.454014, 39.808348),
      LatLng(21.458444, 39.806881),
      LatLng(21.458997, 39.806895),
      LatLng(21.459454, 39.807009),
      LatLng(21.460294, 39.807349),
      LatLng(21.460941, 39.807351),
      LatLng(21.461491, 39.807147),
      LatLng(21.462211, 39.806689),
    ],
  ),
  StreetSegment(
    name: 'Al Masjid Al Haram Road',
    arabicName: 'طريق المسجد الحرام',
    status: StreetStatus.closed,
    points: <LatLng>[
      LatLng(21.440253, 39.839586),
      LatLng(21.440353, 39.840876),
      LatLng(21.440362, 39.841808),
      LatLng(21.439994, 39.844215),
      LatLng(21.439736, 39.844874),
      LatLng(21.43837, 39.846581),
      LatLng(21.437365, 39.847094),
      LatLng(21.4335, 39.848714),
      LatLng(21.432834, 39.849178),
      LatLng(21.432491, 39.849549),
      LatLng(21.432326, 39.849834),
      LatLng(21.431351, 39.851929),
      LatLng(21.431178, 39.852201),
      LatLng(21.429324, 39.854002),
      LatLng(21.427836, 39.85573),
      LatLng(21.427075, 39.856465),
      LatLng(21.426235, 39.856807),
      LatLng(21.425604, 39.856788),
      LatLng(21.422512, 39.856339),
      LatLng(21.421808, 39.856419),
      LatLng(21.421301, 39.856673),
      LatLng(21.414752, 39.862623),
      LatLng(21.407322, 39.869889),
      LatLng(21.401571, 39.877904),
      LatLng(21.397834, 39.885932),
      LatLng(21.394909, 39.892381),
      LatLng(21.394283, 39.893456),
      LatLng(21.392111, 39.896056),
      LatLng(21.389417, 39.899133),
      LatLng(21.388081, 39.900204),
      LatLng(21.385703, 39.901558),
      LatLng(21.384944, 39.902257),
      LatLng(21.384284, 39.903248),
      LatLng(21.384088, 39.903806),
      LatLng(21.383983, 39.904307),
      LatLng(21.383964, 39.905225),
      LatLng(21.384278, 39.907251),
      LatLng(21.384672, 39.908336),
    ],
  ),
  StreetSegment(
    name: 'Al Taqwa Street',
    arabicName: 'شارع التقوى',
    status: StreetStatus.checkpoint,
    points: <LatLng>[
      LatLng(21.397368, 39.826016),
      LatLng(21.397561, 39.825286),
      LatLng(21.398837, 39.823515),
      LatLng(21.401182, 39.820459),
      LatLng(21.401519, 39.819895),
      LatLng(21.402708, 39.816639),
      LatLng(21.403054, 39.816089),
    ],
  ),
  StreetSegment(
    name: 'Al-Hajj Street',
    arabicName: 'شارع الحج',
    status: StreetStatus.checkpoint,
    nextStatus: StreetStatus.closed,
    minutesUntilChange: 18,
    points: <LatLng>[
      LatLng(21.426294, 39.862678),
      LatLng(21.430149, 39.861704),
      LatLng(21.430687, 39.861536),
      LatLng(21.431166, 39.861284),
      LatLng(21.43199, 39.860689),
      LatLng(21.434192, 39.8586),
      LatLng(21.436811, 39.856283),
      LatLng(21.438938, 39.854609),
      LatLng(21.440396, 39.853611),
      LatLng(21.444297, 39.851385),
      LatLng(21.4464, 39.850398),
      LatLng(21.448997, 39.848862),
      LatLng(21.450083, 39.848338),
      LatLng(21.452199, 39.847529),
      LatLng(21.455048, 39.846573),
      LatLng(21.455454, 39.846225),
      LatLng(21.457178, 39.845067),
      LatLng(21.458195, 39.844308),
      LatLng(21.459199, 39.843739),
    ],
  ),
  StreetSegment(
    name: 'As Sahah Street',
    arabicName: 'شارع الساحة',
    status: StreetStatus.closed,
    points: <LatLng>[
      LatLng(21.436001, 39.847655),
      LatLng(21.434401, 39.847602),
      LatLng(21.434093, 39.847535),
      LatLng(21.433743, 39.847367),
      LatLng(21.432238, 39.84708),
      LatLng(21.43087, 39.846627),
    ],
  ),
  StreetSegment(
    name: 'Ash Shaikh Abdullah Khayyat',
    arabicName: 'الشيخ عبدالله الخياط',
    status: StreetStatus.checkpoint,
    points: <LatLng>[
      LatLng(21.401727, 39.863861),
      LatLng(21.401844, 39.864074),
      LatLng(21.401809, 39.864212),
      LatLng(21.392567, 39.881922),
    ],
  ),
  StreetSegment(
    name: 'At Taif Road',
    arabicName: 'طريق الأمير سلطان',
    status: StreetStatus.checkpoint,
    points: <LatLng>[
      LatLng(21.421167, 39.849191),
      LatLng(21.420947, 39.851183),
      LatLng(21.42067, 39.851827),
      LatLng(21.420443, 39.852143),
      LatLng(21.420171, 39.852385),
      LatLng(21.41742, 39.854526),
    ],
  ),
  StreetSegment(
    name: 'Hussain Arab Street',
    arabicName: 'شارع حسين عرب',
    status: StreetStatus.open,
    points: <LatLng>[
      LatLng(21.432099, 39.807906),
      LatLng(21.432108, 39.807181),
      LatLng(21.432205, 39.806613),
      LatLng(21.433329, 39.804393),
      LatLng(21.433616, 39.803541),
      LatLng(21.433612, 39.803228),
      LatLng(21.433525, 39.802962),
      LatLng(21.43283, 39.801843),
      LatLng(21.432697, 39.801491),
      LatLng(21.432612, 39.800772),
      LatLng(21.432755, 39.800055),
      LatLng(21.433131, 39.799545),
      LatLng(21.43524, 39.797215),
      LatLng(21.43764, 39.793473),
    ],
  ),
  StreetSegment(
    name: 'Ibrahim Al Khalil Road',
    arabicName: 'ابراهيم الخليل',
    status: StreetStatus.checkpoint,
    nextStatus: StreetStatus.closed,
    minutesUntilChange: 45,
    points: <LatLng>[
      LatLng(21.391905, 39.812717),
      LatLng(21.392123, 39.812177),
      LatLng(21.392133, 39.811712),
      LatLng(21.391378, 39.809927),
      LatLng(21.391054, 39.809546),
      LatLng(21.390527, 39.809233),
      LatLng(21.387399, 39.808446),
      LatLng(21.385867, 39.807873),
      LatLng(21.384042, 39.807385),
      LatLng(21.384873, 39.807508),
      LatLng(21.389588, 39.80885),
      LatLng(21.391314, 39.809206),
      LatLng(21.393108, 39.809435),
    ],
  ),
  StreetSegment(
    name: 'Jabal Al Kaabah Street',
    arabicName: 'شارع جبل الكعبة',
    status: StreetStatus.closed,
    points: <LatLng>[
      LatLng(21.421993, 39.821937),
      LatLng(21.422424, 39.821832),
      LatLng(21.423528, 39.821193),
      LatLng(21.424523, 39.820419),
      LatLng(21.425005, 39.820139),
      LatLng(21.426266, 39.819626),
      LatLng(21.427408, 39.818877),
      LatLng(21.42846, 39.818395),
      LatLng(21.429292, 39.817671),
    ],
  ),
  StreetSegment(
    name: 'King Abdul Aziz Road 38',
    arabicName: 'طريق 38 - طريق الملك عبدالعزيز',
    status: StreetStatus.checkpoint,
    nextStatus: StreetStatus.open,
    minutesUntilChange: 30,
    points: <LatLng>[
      LatLng(21.39715, 39.899336),
      LatLng(21.396626, 39.89971),
      LatLng(21.393164, 39.901049),
      LatLng(21.38997, 39.901965),
      LatLng(21.387849, 39.902671),
      LatLng(21.387095, 39.903106),
      LatLng(21.386568, 39.903601),
      LatLng(21.386295, 39.90396),
      LatLng(21.385909, 39.904669),
      LatLng(21.384672, 39.908336),
      LatLng(21.383913, 39.910883),
      LatLng(21.382804, 39.91363),
      LatLng(21.382135, 39.914725),
      LatLng(21.379707, 39.917696),
      LatLng(21.377344, 39.920041),
      LatLng(21.376581, 39.920603),
      LatLng(21.363377, 39.928688),
      LatLng(21.362948, 39.929004),
      LatLng(21.362203, 39.929761),
      LatLng(21.361604, 39.930732),
      LatLng(21.361348, 39.931402),
      LatLng(21.361144, 39.932201),
      LatLng(21.361088, 39.932728),
      LatLng(21.361078, 39.933495),
      LatLng(21.361653, 39.93968),
      LatLng(21.361767, 39.941756),
      LatLng(21.361544, 39.94271),
      LatLng(21.359815, 39.947173),
      LatLng(21.359569, 39.947684),
      LatLng(21.359241, 39.94815),
      LatLng(21.358845, 39.948601),
      LatLng(21.357967, 39.949319),
      LatLng(21.353665, 39.952114),
      LatLng(21.352801, 39.952615),
      LatLng(21.351903, 39.953046),
      LatLng(21.351519, 39.953053),
    ],
  ),
  StreetSegment(
    name: 'King Abdullah Road - Road 25',
    arabicName: 'طريق 25 - طريق الملك عبدالله بن عبدالعزيز',
    status: StreetStatus.checkpoint,
    points: <LatLng>[
      LatLng(21.37312, 39.899432),
      LatLng(21.379154, 39.894787),
      LatLng(21.380474, 39.893587),
      LatLng(21.381266, 39.892699),
      LatLng(21.38181, 39.891956),
      LatLng(21.385028, 39.886907),
      LatLng(21.385532, 39.886211),
      LatLng(21.386804, 39.884973),
    ],
  ),
  StreetSegment(
    name: 'King Fahd Road',
    arabicName: 'طريق الملك فهد',
    status: StreetStatus.open,
    points: <LatLng>[
      LatLng(21.430038, 39.864056),
      LatLng(21.431392, 39.861638),
      LatLng(21.432015, 39.860183),
      LatLng(21.432313, 39.859193),
      LatLng(21.432638, 39.857796),
      LatLng(21.432781, 39.856516),
      LatLng(21.432816, 39.85504),
      LatLng(21.432098, 39.849647),
      LatLng(21.431856, 39.848862),
      LatLng(21.43087, 39.846627),
      LatLng(21.430611, 39.845804),
      LatLng(21.43026, 39.843289),
    ],
  ),
  StreetSegment(
    name: 'King Faisal Road',
    arabicName: 'طريق الملك فيصل',
    status: StreetStatus.checkpoint,
    points: <LatLng>[
      LatLng(21.452235, 39.866777),
      LatLng(21.451624, 39.865892),
      LatLng(21.450886, 39.865081),
      LatLng(21.445792, 39.860638),
      LatLng(21.443513, 39.858905),
      LatLng(21.440343, 39.857036),
      LatLng(21.439762, 39.856577),
      LatLng(21.43941, 39.856187),
      LatLng(21.438818, 39.85526),
      LatLng(21.438622, 39.854798),
      LatLng(21.438495, 39.854237),
      LatLng(21.438424, 39.853265),
      LatLng(21.438471, 39.852788),
      LatLng(21.438715, 39.851441),
      LatLng(21.439536, 39.847795),
      LatLng(21.440112, 39.844932),
      LatLng(21.440428, 39.842913),
      LatLng(21.440586, 39.840787),
    ],
  ),
  StreetSegment(
    name: 'King Khalid Bridge 15',
    arabicName: 'طريق 15- جسر الملك خالد',
    status: StreetStatus.open,
    points: <LatLng>[
      LatLng(21.413261, 39.880544),
      LatLng(21.41446, 39.881134),
      LatLng(21.416329, 39.882209),
      LatLng(21.419676, 39.883875),
    ],
  ),
  StreetSegment(
    name: 'Prince Mansour Bin Abdulaziz Street',
    arabicName: 'شارع المنصور',
    status: StreetStatus.open,
    points: <LatLng>[
      LatLng(21.420425, 39.806708),
      LatLng(21.417128, 39.806713),
      LatLng(21.414349, 39.806872),
      LatLng(21.412704, 39.807256),
      LatLng(21.411082, 39.807859),
      LatLng(21.408988, 39.808458),
      LatLng(21.407687, 39.808743),
      LatLng(21.399844, 39.809863),
      LatLng(21.398842, 39.810161),
      LatLng(21.398259, 39.810029),
    ],
  ),
  StreetSegment(
    name: 'Quasr Ad Diyafa Street',
    arabicName: 'قصر الضيافة',
    status: StreetStatus.closed,
    points: <LatLng>[
      LatLng(21.425017, 39.790406),
      LatLng(21.425909, 39.789754),
      LatLng(21.426382, 39.789484),
      LatLng(21.426978, 39.789284),
      LatLng(21.427578, 39.789233),
      LatLng(21.427966, 39.789275),
      LatLng(21.43175, 39.790245),
      LatLng(21.432108, 39.790285),
      LatLng(21.433087, 39.790285),
      LatLng(21.439083, 39.790005),
      LatLng(21.439306, 39.790037),
      LatLng(21.439542, 39.790244),
    ],
  ),
  StreetSegment(
    name: 'Second Ring Road',
    arabicName: 'الدائري الثاني',
    status: StreetStatus.checkpoint,
    points: <LatLng>[
      LatLng(21.410715, 39.804601),
      LatLng(21.409284, 39.798819),
    ],
  ),
  StreetSegment(
    name: 'Sidqi Street',
    arabicName: 'شارع صدقي',
    status: StreetStatus.open,
    points: <LatLng>[
      LatLng(21.414546, 39.862825),
      LatLng(21.415749, 39.864382),
      LatLng(21.416257, 39.864879),
      LatLng(21.41683, 39.865079),
      LatLng(21.417499, 39.865099),
      LatLng(21.421507, 39.864437),
      LatLng(21.421894, 39.864438),
      LatLng(21.422195, 39.864533),
      LatLng(21.423065, 39.865105),
      LatLng(21.423201, 39.865108),
      LatLng(21.423343, 39.864905),
      LatLng(21.42397, 39.863405),
      LatLng(21.424298, 39.862891),
      LatLng(21.424592, 39.862599),
    ],
  ),
  StreetSegment(
    name: 'Umm Al Qura Road',
    arabicName: 'طريق أم القرى',
    status: StreetStatus.checkpoint,
    nextStatus: StreetStatus.open,
    minutesUntilChange: 60,
    points: <LatLng>[
      LatLng(21.423408, 39.808503),
      LatLng(21.424288, 39.81416),
      LatLng(21.424294, 39.8149),
      LatLng(21.424003, 39.818018),
      LatLng(21.423822, 39.819153),
      LatLng(21.42371, 39.819524),
      LatLng(21.422206, 39.820991),
      LatLng(21.421806, 39.821715),
      LatLng(21.421818, 39.821901),
      LatLng(21.421941, 39.821954),
    ],
  ),
];
