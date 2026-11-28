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

  static final RegExp _egyptianMobile = RegExp(r'^01[0125][0-9]{8}$');

  /// Pre-fills name/phone from the saved profile, without overwriting
  /// anything the customer already typed.
  void prefillFrom(UserModel user) {
    if (name.text.isEmpty) name.text = user.name;
    if (phone.text.isEmpty) {
      var digits = user.phone.replaceAll(RegExp(r'\D'), '');
      if (digits.startsWith('20') && digits.length == 12) {
        digits = '0${digits.substring(2)}';
      }
      if (_egyptianMobile.hasMatch(digits)) phone.text = digits;
    }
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
    );
  }

  void dispose() {
    name.dispose();
    phone.dispose();
    city.dispose();
    address.dispose();
    governorate.dispose();
  }
}
