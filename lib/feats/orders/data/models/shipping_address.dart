class ShippingAddress {
  const ShippingAddress({
    required this.fullName,
    required this.phone,
    required this.governorate,
    required this.city,
    required this.address,
  });

  factory ShippingAddress.fromJson(Map<String, dynamic> json) {
    String text(String key) => (json[key] as String?) ?? '';
    return ShippingAddress(
      fullName: text('fullName'),
      phone: text('phone'),
      governorate: text('governorate'),
      city: text('city'),
      address: text('address'),
    );
  }

  final String fullName;
  final String phone;
  final String governorate;
  final String city;
  final String address;

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'phone': phone,
    'governorate': governorate,
    'city': city,
    'address': address,
  };
}
