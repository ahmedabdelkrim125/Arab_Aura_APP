import 'package:flutter/material.dart';

import '../../auth/data/models/user_model.dart';
import '../data/models/shipping_address.dart';

/// Owns the address form's state so it survives moving between checkout steps
/// (the step widgets get rebuilt, the controller doesn't).
class AddressFormController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController name = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final TextEditingController city = TextEditingController();
  final TextEditingController address = TextEditingController();
  final ValueNotifier<String?> governorate = ValueNotifier<String?>(null);
  final ValueNotifier<double?> lat = ValueNotifier<double?>(null);
  final ValueNotifier<double?> lng = ValueNotifier<double?>(null);

  static final RegExp _egyptianMobile = RegExp(r'^01[0125][0-9]{8}$');

  /// Pre-fills name/phone from the profile, without overwriting anything the
  /// customer already typed.
  void prefillFrom(UserModel user) {
    if (name.text.isEmpty) name.text = user.name;
    if (phone.text.isEmpty) phone.text = _egyptianPhone(user.phone) ?? '';
  }

  /// Pre-fills from the last used address. Name/phone are only taken from it
  /// when the profile didn't provide them.
  void prefillFromAddress(ShippingAddress saved) {
    if (name.text.isEmpty) name.text = saved.fullName;
    if (phone.text.isEmpty) phone.text = saved.phone;
    if (city.text.isEmpty) city.text = saved.city;
    if (address.text.isEmpty) address.text = saved.address;
    governorate.value ??= saved.governorate;
    lat.value ??= saved.lat;
    lng.value ??= saved.lng;
  }

  void setCoordinates(double latitude, double longitude) {
    lat.value = latitude;
    lng.value = longitude;
  }

  bool get hasPhone => phone.text.isNotEmpty;

  /// Normalizes +20 / 20 / 10-digit forms to the local 01XXXXXXXXX format.
  static String? _egyptianPhone(String raw) {
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('0020')) digits = digits.substring(4);
    if (digits.startsWith('20') && digits.length == 12) {
      digits = digits.substring(2);
    }
    if (digits.length == 10 && digits.startsWith('1')) digits = '0$digits';
    return _egyptianMobile.hasMatch(digits) ? digits : null;
  }

  /// Returns the address when every field is valid, otherwise null (and the
  /// form shows its inline errors).
  ShippingAddress? validated() {
    final valid = formKey.currentState?.validate() ?? false;
    final selected = governorate.value;
    if (!valid || selected == null) return null;
    return ShippingAddress(
      fullName: name.text.trim(),
      phone: phone.text.trim(),
      governorate: selected,
      city: city.text.trim(),
      address: address.text.trim(),
      lat: lat.value,
      lng: lng.value,
    );
  }

  void dispose() {
    name.dispose();
    phone.dispose();
    city.dispose();
    address.dispose();
    governorate.dispose();
    lat.dispose();
    lng.dispose();
  }
}
