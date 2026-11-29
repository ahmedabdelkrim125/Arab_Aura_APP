import 'dart:async';
import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/widgets/app_text_field.dart';

class ProductSearchField extends StatefulWidget {
  final ValueChanged<String> onSearch;

  const ProductSearchField({super.key, required this.onSearch});

  @override
  State<ProductSearchField> createState() => _ProductSearchFieldState();
}

class _ProductSearchFieldState extends State<ProductSearchField> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  void _changed(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 450),
      () => widget.onSearch(value),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return AppTextField(
      controller: _controller,
      hint: strings.homeSearchHint,
      prefixIcon: SolarIconsOutline.magnifier,
      textInputAction: TextInputAction.search,
      onChanged: _changed,
    );
  }
}
