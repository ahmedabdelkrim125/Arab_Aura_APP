class ShippingAddress {
  const ShippingAddress({
    required this.fullName,
    required this.phone,
    required this.governorate,
    required this.city,
    required this.address,
    this.lat,
    this.lng,
  });

  factory ShippingAddress.fromJson(Map<String, dynamic> json) {
    String text(String key) => (json[key] as String?) ?? '';
    return ShippingAddress(
      fullName: text('fullName'),
      phone: text('phone'),
      governorate: text('governorate'),
      city: text('city'),
      address: text('address'),
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
    );
  }

  final String fullName;
  final String phone;
  final String governorate;
  final String city;
  final String address;
  final double? lat;
  final double? lng;

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'phone': phone,
    'governorate': governorate,
    'city': city,
    'address': address,
    if (lat != null && lng != null) ...{'lat': lat, 'lng': lng},
  };
}
