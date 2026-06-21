import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'app_language.dart';

/// Groups landmarks by their function, driving both the card badge colour
/// and the category label shown to the user.
enum LandmarkCategory {
  mosque,
  mountain,
  ritualSite,
  historicSite,
  infrastructure;

  String displayLabel(AppLanguage l) => l.isArabic ? _ar : _en;

  IconData get icon => switch (this) {
        mosque => Icons.mosque,
        mountain => Icons.terrain,
        ritualSite => Icons.star_rounded,
        historicSite => Icons.history_edu,
        infrastructure => Icons.location_city,
      };

  Color get color => switch (this) {
        mosque => const Color(0xFF1F6F43),
        mountain => const Color(0xFF7B5E3C),
        ritualSite => const Color(0xFFC9A227),
        historicSite => const Color(0xFF5A4FCF),
        infrastructure => const Color(0xFF8A6D1A),
      };

  String get _en => switch (this) {
        mosque => 'Mosque',
        mountain => 'Holy Mountain',
        ritualSite => 'Ḥajj Ritual Site',
        historicSite => 'Historic Site',
        infrastructure => 'Landmark',
      };

  String get _ar => switch (this) {
        mosque => 'مسجد',
        mountain => 'جبل مقدّس',
        ritualSite => 'موقع الحج',
        historicSite => 'موقع تاريخي',
        infrastructure => 'معلم',
      };
}

/// A notable place in and around Mecca highlighted on the map.
class Landmark {
  const Landmark({
    required this.name,
    required this.arabicName,
    required this.description,
    required this.arabicDescription,
    required this.point,
    required this.icon,
    required this.color,
    required this.category,
    this.hajjEssential = false,
  });

  final String name;
  final String arabicName;
  final String description;
  final String arabicDescription;
  final LatLng point;
  final IconData icon;
  final Color color;
  final LandmarkCategory category;

  /// True for the places where an actual rite of Ḥajj is performed —
  /// these get a gold star on their pin and a gold chip on their card.
  final bool hajjEssential;

  String displayName(AppLanguage l) => l.isArabic ? arabicName : name;
  String secondaryName(AppLanguage l) => l.isArabic ? name : arabicName;
  String displayDescription(AppLanguage l) =>
      l.isArabic ? arabicDescription : description;
}

/// The Kaaba — the spiritual centre of the city and the default map focus.
const LatLng kaaba = LatLng(21.422487, 39.826206);

/// Curated Hajj-season landmarks across Mecca and the holy sites.
const List<Landmark> meccaLandmarks = <Landmark>[
  // ── Core Ḥaram ─────────────────────────────────────────────────────────────
  Landmark(
    name: 'The Kaaba',
    arabicName: 'الكعبة المشرّفة',
    description:
        'The cube-shaped House of God at the heart of Masjid al-Ḥaram, '
        'the holiest site in Islam and the focal point of Ḥajj and Umrah.',
    arabicDescription:
        'بيت الله المكعّب في وسط المسجد الحرام، أقدس البقاع في الإسلام '
        'ومحور الحج والعمرة.',
    point: kaaba,
    icon: Icons.account_balance,
    color: Color(0xFF1B1B1B),
    category: LandmarkCategory.historicSite,
    hajjEssential: true,
  ),
  Landmark(
    name: 'Masjid al-Ḥaram',
    arabicName: 'المسجد الحرام',
    description:
        'The Great Mosque of Mecca — the largest mosque in the world, '
        'encircling the Kaaba. Pilgrims perform Tawaf (circumambulation) '
        'and Sa\'i here during Ḥajj.',
    arabicDescription:
        'أكبر مسجد في العالم، يحيط بالكعبة المشرّفة. يؤدّي الحجّاج '
        'هنا الطواف والسعي في أثناء الحج.',
    point: LatLng(21.422510, 39.825630),
    icon: Icons.mosque,
    color: Color(0xFF1F6F43),
    category: LandmarkCategory.mosque,
    hajjEssential: true,
  ),
  Landmark(
    name: 'Zamzam Well',
    arabicName: 'بئر زمزم',
    description:
        'The sacred well inside Masjid al-Ḥaram whose water pilgrims '
        'drink as a blessed act of worship — flowing for over 4,000 years.',
    arabicDescription:
        'البئر المقدّسة داخل المسجد الحرام التي يشرب الحجّاج ماءها '
        'تعبّداً، وقد تفجّرت منذ أكثر من أربعة آلاف عام.',
    point: LatLng(21.422624, 39.826848),
    icon: Icons.water_drop,
    color: Color(0xFF0E789B),
    category: LandmarkCategory.ritualSite,
  ),
  Landmark(
    name: 'Al-Ṣafā & Al-Marwah',
    arabicName: 'الصفا والمروة',
    description:
        'The two small hills inside the Grand Mosque between which pilgrims '
        'walk seven times (Sa\'i), commemorating Hagar\'s search for water.',
    arabicDescription:
        'التلّان الصغيران داخل المسجد الحرام يسعى بينهما الحجّاج سبعة '
        'أشواط، إحياءً لذكرى سعي السيّدة هاجر بحثاً عن الماء.',
    point: LatLng(21.423100, 39.827700),
    icon: Icons.directions_walk,
    color: Color(0xFF2E8B57),
    category: LandmarkCategory.ritualSite,
    hajjEssential: true,
  ),

  // ── Abraj & Infrastructure ──────────────────────────────────────────────────
  Landmark(
    name: 'Abraj Al-Bait',
    arabicName: 'أبراج البيت',
    description:
        'The Makkah Royal Clock Tower complex — among the tallest buildings '
        'in the world, housing hotels for pilgrims and overlooking the Ḥaram.',
    arabicDescription:
        'مجمّع برج الساعة الملكي، من أطول المباني في العالم، يضمّ فنادق '
        'للحجّاج ويطلّ على المسجد الحرام.',
    point: LatLng(21.418700, 39.825600),
    icon: Icons.location_city,
    color: Color(0xFF8A6D1A),
    category: LandmarkCategory.infrastructure,
  ),

  // ── Holy Mountains ──────────────────────────────────────────────────────────
  Landmark(
    name: 'Jabal al-Nour',
    arabicName: 'جبل النور',
    description:
        'The "Mountain of Light", containing the Cave of Ḥira where '
        'Prophet Muḥammad ﷺ received the first revelation of the Quran.',
    arabicDescription:
        'جبل النور الذي يحتضن غار حراء حيث نزل الوحي بأول آيات '
        'القرآن الكريم على النبي محمد ﷺ.',
    point: LatLng(21.457500, 39.859700),
    icon: Icons.landscape,
    color: Color(0xFF7B5E3C),
    category: LandmarkCategory.mountain,
  ),
  Landmark(
    name: 'Jabal Thawr',
    arabicName: 'جبل ثور',
    description:
        'A mountain south of Mecca containing the Cave of Thawr, where '
        'the Prophet ﷺ and Abu Bakr hid for three days during the Hijra.',
    arabicDescription:
        'جبل يقع جنوب مكة ويحتضن غار ثور، حيث اختبأ النبي ﷺ وأبو بكر '
        'الصدّيق ثلاثة أيام في طريق الهجرة.',
    point: LatLng(21.393600, 39.813200),
    icon: Icons.terrain,
    color: Color(0xFF6B4C2A),
    category: LandmarkCategory.mountain,
  ),
  Landmark(
    name: 'Mount Arafat',
    arabicName: 'جبل الرحمة',
    description:
        'The "Mountain of Mercy" on the plain of Arafat — the climax of '
        'Ḥajj. Standing here on the 9th of Dhul-Ḥijja is obligatory.',
    arabicDescription:
        'جبل الرحمة في صعيد عرفات، ذروة مناسك الحج. الوقوف فيه يوم '
        'التاسع من ذي الحجّة ركن أساسي في الحج.',
    point: LatLng(21.354400, 39.984200),
    icon: Icons.terrain,
    color: Color(0xFF9B6B3A),
    category: LandmarkCategory.mountain,
    hajjEssential: true,
  ),

  // ── Ḥajj Ritual Sites ──────────────────────────────────────────────────────
  Landmark(
    name: 'Mina',
    arabicName: 'مِنى',
    description:
        'The "City of Tents" — a vast tent city just east of Mecca where '
        'two million pilgrims spend the Ḥajj days of Tashrīq.',
    arabicDescription:
        'مدينة الخيام شرق مكة حيث يقيم ملايين الحجّاج في أيام '
        'التشريق.',
    point: LatLng(21.413300, 39.893300),
    icon: Icons.holiday_village,
    color: Color(0xFF2E6F9E),
    category: LandmarkCategory.ritualSite,
    hajjEssential: true,
  ),
  Landmark(
    name: 'Jamarat Bridge',
    arabicName: 'جسر الجمرات',
    description:
        'The multi-level bridge in Mina where pilgrims cast pebbles at '
        'three stone pillars symbolising the rejection of Satan.',
    arabicDescription:
        'جسر متعدّد الطوابق في منى يرمي فيه الحجّاج الجمرات الثلاث '
        'رمزاً لرجم الشيطان.',
    point: LatLng(21.422000, 39.873000),
    icon: Icons.adjust,
    color: Color(0xFF5A4FCF),
    category: LandmarkCategory.ritualSite,
    hajjEssential: true,
  ),
  Landmark(
    name: 'Muzdalifah',
    arabicName: 'مزدلفة',
    description:
        'The open plain between Arafat and Mina. Pilgrims spend the night '
        'here after Arafat and collect the 70 pebbles for the Jamarat.',
    arabicDescription:
        'المشعر المقدّس بين عرفة ومنى. يبيت فيه الحجّاج ليلة العيد '
        'ويلتقطون حصى الجمرات السبعين.',
    point: LatLng(21.389200, 39.918900),
    icon: Icons.nights_stay,
    color: Color(0xFF3F5BA9),
    category: LandmarkCategory.ritualSite,
    hajjEssential: true,
  ),
  Landmark(
    name: 'Wadi Muḥassar',
    arabicName: 'وادي مُحسّر',
    description:
        'The valley between Muzdalifah and Mina where pilgrims are '
        'encouraged to walk quickly — a boundary between the two rites.',
    arabicDescription:
        'الوادي الفاصل بين مزدلفة ومنى، يُستحبّ للحجّاج الإسراع '
        'فيه وهو علامة على انتقال الشعيرة.',
    point: LatLng(21.403300, 39.882000),
    icon: Icons.transfer_within_a_station,
    color: Color(0xFF4A7C6B),
    category: LandmarkCategory.ritualSite,
  ),

  // ── Mosques ─────────────────────────────────────────────────────────────────
  Landmark(
    name: 'Masjid al-Khayf',
    arabicName: 'مسجد الخيف',
    description:
        'One of the most important mosques in Mina, located at the base '
        'of Jabal Thabir. Seventy prophets are said to have prayed here.',
    arabicDescription:
        'من أبرز مساجد منى، يقع عند سفح جبل ثابر. يُقال إنّ سبعين '
        'نبيّاً صلّوا فيه.',
    point: LatLng(21.407500, 39.891200),
    icon: Icons.mosque,
    color: Color(0xFF0D7A5F),
    category: LandmarkCategory.mosque,
  ),
  Landmark(
    name: 'Masjid Nimrah',
    arabicName: 'مسجد نمرة',
    description:
        'The mosque in Arafat from whose pulpit the Ḥajj sermon is '
        'delivered on the Day of Arafah — the holiest day of Ḥajj.',
    arabicDescription:
        'المسجد الذي تُلقى فيه خطبة الحج يوم عرفة، أقدس أيام موسم '
        'الحج، من فوق منبره.',
    point: LatLng(21.357100, 39.981100),
    icon: Icons.mosque,
    color: Color(0xFF176B4A),
    category: LandmarkCategory.mosque,
  ),
  Landmark(
    name: 'Masjid Aisha',
    arabicName: 'مسجد عائشة (التنعيم)',
    description:
        'A mosque at Tan\'eem marking a boundary of the Ḥaram — the '
        'most popular mīqāt for residents of Mecca entering iḥrām for Umrah.',
    arabicDescription:
        'مسجد في التنعيم على حدود الحرم، أشهر ميقات لأهل مكة '
        'للإحرام بالعمرة.',
    point: LatLng(21.450600, 39.790600),
    icon: Icons.mosque,
    color: Color(0xFF1F6F43),
    category: LandmarkCategory.mosque,
  ),
  Landmark(
    name: 'Masjid al-Mash\'ar al-Ḥaram',
    arabicName: 'مسجد المشعر الحرام',
    description:
        'The mosque in Muzdalifah marking the "Sacred Monument" mentioned '
        'in the Quran, where pilgrims make du\'a after the night of Muzdalifah.',
    arabicDescription:
        'مسجد في مزدلفة عند المشعر الحرام المذكور في القرآن الكريم، '
        'يدعو عنده الحجّاج بعد مبيت مزدلفة.',
    point: LatLng(21.386211, 39.912486),
    icon: Icons.mosque,
    color: Color(0xFF2C6E63),
    category: LandmarkCategory.mosque,
  ),
  Landmark(
    name: 'Masjid al-Jinn',
    arabicName: 'مسجد الجن',
    description:
        'A historic mosque near Jannat al-Mu\'alla, built where a group of '
        'jinn is said to have pledged allegiance after hearing the Quran.',
    arabicDescription:
        'مسجد تاريخي قرب مقبرة المعلاة، بُني في الموضع الذي يُروى أنّ '
        'نفراً من الجن بايعوا فيه بعد سماع القرآن.',
    point: LatLng(21.433390, 39.828925),
    icon: Icons.mosque,
    color: Color(0xFF466B8F),
    category: LandmarkCategory.mosque,
  ),
  Landmark(
    name: 'Jannat al-Mu\'alla',
    arabicName: 'مقبرة المعلاة',
    description:
        'Mecca\'s historic cemetery, resting place of Khadijah — the '
        'Prophet\'s ﷺ wife — and many of his ancestors and companions.',
    arabicDescription:
        'مقبرة مكة التاريخية، فيها قبر السيدة خديجة رضي الله عنها زوج '
        'النبي ﷺ وعدد من أجداده وأصحابه.',
    point: LatLng(21.435132, 39.828807),
    icon: Icons.park,
    color: Color(0xFF5F7161),
    category: LandmarkCategory.historicSite,
  ),
  Landmark(
    name: 'Kiswa Factory',
    arabicName: 'مصنع كسوة الكعبة',
    description:
        'The factory where the Kiswa — the black silk cloth embroidered with '
        'gold that drapes the Kaaba — is woven anew every Ḥajj season.',
    arabicDescription:
        'المصنع الذي تُنسج فيه كسوة الكعبة المشرّفة من الحرير الأسود '
        'المطرّز بالذهب، وتُجدَّد في كل موسم حج.',
    point: LatLng(21.434295, 39.756387),
    icon: Icons.design_services,
    color: Color(0xFF7A4E8C),
    category: LandmarkCategory.infrastructure,
  ),
  Landmark(
    name: 'Hira Cultural District',
    arabicName: 'حي حراء الثقافي',
    description:
        'A museum district at the foot of Jabal al-Nour telling the story '
        'of the Revelation — a major visitor destination in Ḥajj season.',
    arabicDescription:
        'حي ثقافي ومتحفي عند سفح جبل النور يروي قصة الوحي، من أبرز '
        'وجهات الزوّار في موسم الحج.',
    point: LatLng(21.456900, 39.867730),
    icon: Icons.museum,
    color: Color(0xFFB05A2F),
    category: LandmarkCategory.historicSite,
  ),
];
