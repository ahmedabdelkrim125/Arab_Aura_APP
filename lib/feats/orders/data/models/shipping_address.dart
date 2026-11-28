class ShippingAddress {
  const ShippingAddress({
    required this.fullName,
    required this.phone,
    required this.governorate,
    required this.city,
    required this.address,
  });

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
