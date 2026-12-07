import 'package:latlong2/latlong.dart';

/// Offline lookup of approximate coordinates for Egyptian governorates and
/// popular cities.
///
/// The orders API only returns a postal-style address (governorate / city /
/// street) and no coordinates, so destinations on the maps are placed at the
/// city centre with a tiny deterministic offset per order. They are
/// **approximate** and the UI says so.
class EgyptGeo {
  EgyptGeo._();

  static const LatLng defaultCenter = LatLng(30.0444, 31.2357);

  static const Map<String, LatLng> _cities = {
    // Greater Cairo / Giza
    '6 اكتوبر': LatLng(29.9723, 30.9412),
    'السادس من اكتوبر': LatLng(29.9723, 30.9412),
    '6th october': LatLng(29.9723, 30.9412),
    'الشيخ زايد': LatLng(30.0074, 30.9733),
    'sheikh zayed': LatLng(30.0074, 30.9733),
    'الحصري': LatLng(29.9723, 30.9412),
    'مدينه نصر': LatLng(30.0561, 31.3300),
    'nasr city': LatLng(30.0561, 31.3300),
    'التجمع': LatLng(30.0074, 31.4913),
    'new cairo': LatLng(30.0074, 31.4913),
    'المعادي': LatLng(29.9602, 31.2569),
    'maadi': LatLng(29.9602, 31.2569),
    'الهرم': LatLng(29.9871, 31.2118),
    'المهندسين': LatLng(30.0561, 31.2000),
    'الدقي': LatLng(30.0384, 31.2120),
    'مصر الجديده': LatLng(30.0875, 31.3225),
    'heliopolis': LatLng(30.0875, 31.3225),
    'العبور': LatLng(30.2000, 31.4700),
    'العاشر من رمضان': LatLng(30.2926, 31.7415),
    'الشروق': LatLng(30.1200, 31.6100),
    'بدر': LatLng(30.1400, 31.7300),
    // Delta & others commonly used in the sample data
    'شبين الكوم': LatLng(30.5611, 31.0125),
    'shebin el kom': LatLng(30.5611, 31.0125),
    'بنها': LatLng(30.4660, 31.1848),
    'طنطا': LatLng(30.7865, 31.0004),
    'المنصوره': LatLng(31.0409, 31.3785),
    'الزقازيق': LatLng(30.5877, 31.5020),
    'دمنهور': LatLng(31.0341, 30.4682),
    'الغردقه': LatLng(27.2579, 33.8116),
    'شرم الشيخ': LatLng(27.9158, 34.3300),
    'العين السخنه': LatLng(29.6000, 32.3200),
  };

  static const Map<String, LatLng> _governorates = {
    'القاهره': LatLng(30.0444, 31.2357),
    'cairo': LatLng(30.0444, 31.2357),
    'الجيزه': LatLng(30.0131, 31.2089),
    'giza': LatLng(30.0131, 31.2089),
    'الاسكندريه': LatLng(31.2001, 29.9187),
    'alexandria': LatLng(31.2001, 29.9187),
    'القليوبيه': LatLng(30.4660, 31.1848),
    'qalyubia': LatLng(30.4660, 31.1848),
    'الدقهليه': LatLng(31.0409, 31.3785),
    'dakahlia': LatLng(31.0409, 31.3785),
    'الشرقيه': LatLng(30.5877, 31.5020),
    'sharqia': LatLng(30.5877, 31.5020),
    'الغربيه': LatLng(30.7865, 31.0004),
    'gharbia': LatLng(30.7865, 31.0004),
    'المنوفيه': LatLng(30.5611, 31.0125),
    'monufia': LatLng(30.5611, 31.0125),
    'البحيره': LatLng(31.0341, 30.4682),
    'beheira': LatLng(31.0341, 30.4682),
    'كفر الشيخ': LatLng(31.1107, 30.9388),
    'kafr el sheikh': LatLng(31.1107, 30.9388),
    'دمياط': LatLng(31.4165, 31.8133),
    'damietta': LatLng(31.4165, 31.8133),
    'بورسعيد': LatLng(31.2653, 32.3019),
    'port said': LatLng(31.2653, 32.3019),
    'الاسماعيليه': LatLng(30.5965, 32.2715),
    'ismailia': LatLng(30.5965, 32.2715),
    'السويس': LatLng(29.9668, 32.5498),
    'suez': LatLng(29.9668, 32.5498),
    'شمال سيناء': LatLng(31.1316, 33.7984),
    'north sinai': LatLng(31.1316, 33.7984),
    'جنوب سيناء': LatLng(28.2417, 33.6222),
    'south sinai': LatLng(28.2417, 33.6222),
    'الفيوم': LatLng(29.3084, 30.8428),
    'faiyum': LatLng(29.3084, 30.8428),
    'بني سويف': LatLng(29.0661, 31.0994),
    'beni suef': LatLng(29.0661, 31.0994),
    'المنيا': LatLng(28.1099, 30.7503),
    'minya': LatLng(28.1099, 30.7503),
    'اسيوط': LatLng(27.1783, 31.1859),
    'asyut': LatLng(27.1783, 31.1859),
    'سوهاج': LatLng(26.5591, 31.6948),
    'sohag': LatLng(26.5591, 31.6948),
    'قنا': LatLng(26.1551, 32.7160),
    'qena': LatLng(26.1551, 32.7160),
    'الاقصر': LatLng(25.6872, 32.6396),
    'luxor': LatLng(25.6872, 32.6396),
    'اسوان': LatLng(24.0889, 32.8998),
    'aswan': LatLng(24.0889, 32.8998),
    'البحر الاحمر': LatLng(27.2579, 33.8116),
    'red sea': LatLng(27.2579, 33.8116),
    'الوادي الجديد': LatLng(25.4390, 30.5586),
    'new valley': LatLng(25.4390, 30.5586),
    'مطروح': LatLng(31.3543, 27.2373),
    'matrouh': LatLng(31.3543, 27.2373),
  };

  /// Best-effort coordinates for a governorate / city pair. City wins over
  /// governorate. Returns `null` when neither is recognised.
  static LatLng? lookup({String? governorate, String? city}) {
    final cityKey = _normalize(city ?? '');
    if (cityKey.isNotEmpty) {
      final exact = _cities[cityKey];
      if (exact != null) return exact;
      for (final entry in _cities.entries) {
        if (cityKey.contains(entry.key)) return entry.value;
      }
    }
    final govKey = _normalize(governorate ?? '');
    if (govKey.isNotEmpty) {
      final exact = _governorates[govKey];
      if (exact != null) return exact;
      for (final entry in _governorates.entries) {
        if (govKey.contains(entry.key)) return entry.value;
      }
    }
    return null;
  }

  /// Same as [lookup] but spreads orders of the same city a little (~±600 m)
  /// using a stable hash of [seed], so several pins don't stack on one point.
  static LatLng? spread({
    required String seed,
    String? governorate,
    String? city,
  }) {
    final base = lookup(governorate: governorate, city: city);
    if (base == null) return null;
    final h = _fnv1a(seed);
    final dx = ((h & 0xFFFF) / 0xFFFF - 0.5) * 0.012;
    final dy = (((h >> 16) & 0xFFFF) / 0xFFFF - 0.5) * 0.012;
    return LatLng(base.latitude + dy, base.longitude + dx);
  }

  static int _fnv1a(String input) {
    var hash = 0x811C9DC5;
    for (final unit in input.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash;
  }

  static String _normalize(String input) {
    var s = input.trim().toLowerCase();
    if (s.isEmpty) return s;
    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    for (var i = 0; i < arabicDigits.length; i++) {
      s = s.replaceAll(arabicDigits[i], '$i');
    }
    s = s
        .replaceAll(RegExp('[\u064B-\u065F\u0640]'), '')
        .replaceAll(RegExp('[أإآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll(RegExp(r'\s+'), ' ');
    return s;
  }
}
