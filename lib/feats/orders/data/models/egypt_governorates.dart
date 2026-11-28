class Governorate {
  const Governorate(this.ar, this.en);

  /// Arabic name, also the value sent to the API (see Postman: "الجيزة").
  final String ar;
  final String en;

  String label(bool isArabic) => isArabic ? ar : en;
}

class EgyptGovernorates {
  EgyptGovernorates._();

  static const List<Governorate> all = [
    Governorate('القاهرة', 'Cairo'),
    Governorate('الجيزة', 'Giza'),
    Governorate('الإسكندرية', 'Alexandria'),
    Governorate('القليوبية', 'Qalyubia'),
    Governorate('الدقهلية', 'Dakahlia'),
    Governorate('الشرقية', 'Sharqia'),
    Governorate('الغربية', 'Gharbia'),
    Governorate('المنوفية', 'Monufia'),
    Governorate('البحيرة', 'Beheira'),
    Governorate('كفر الشيخ', 'Kafr El Sheikh'),
    Governorate('دمياط', 'Damietta'),
    Governorate('بورسعيد', 'Port Said'),
    Governorate('الإسماعيلية', 'Ismailia'),
    Governorate('السويس', 'Suez'),
    Governorate('شمال سيناء', 'North Sinai'),
    Governorate('جنوب سيناء', 'South Sinai'),
    Governorate('الفيوم', 'Faiyum'),
    Governorate('بني سويف', 'Beni Suef'),
    Governorate('المنيا', 'Minya'),
    Governorate('أسيوط', 'Asyut'),
    Governorate('سوهاج', 'Sohag'),
    Governorate('قنا', 'Qena'),
    Governorate('الأقصر', 'Luxor'),
    Governorate('أسوان', 'Aswan'),
    Governorate('البحر الأحمر', 'Red Sea'),
    Governorate('الوادي الجديد', 'New Valley'),
    Governorate('مطروح', 'Matrouh'),
  ];

  static Governorate? byArabicName(String? name) {
    if (name == null) return null;
    for (final item in all) {
      if (item.ar == name) return item;
    }
    return null;
  }
}
