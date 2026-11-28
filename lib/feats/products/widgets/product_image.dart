import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';

class ProductImage extends StatelessWidget {
  final String? url;

  const ProductImage({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final placeholder = ColoredBox(
      color: palette.fieldFill,
      child: Center(
        child: Icon(
          SolarIconsOutline.gallery,
          size: 32.r,
          color: palette.textSecondary,
        ),
      ),
    );

    if (url == null) return placeholder;

    return Image.network(
      url!,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return placeholder;
      },
      errorBuilder: (context, error, stackTrace) => placeholder,
    );
  }
}
