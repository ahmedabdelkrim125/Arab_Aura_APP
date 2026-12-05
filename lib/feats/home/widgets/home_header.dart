import 'package:flutter/material.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import '../../auth/data/models/user_model.dart';
import '../../cart/widgets/cart_badge_button.dart';
import '../../auth/data/repo/auth_repo.dart';

class HomeHeader extends StatefulWidget {
  const HomeHeader({super.key});

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> {
  late final Future<UserModel?> _user = getIt<AuthRepo>().getSavedUser();

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return FutureBuilder<UserModel?>(
      future: _user,
      builder: (context, snapshot) {
        final name = snapshot.data?.firstName ?? '';
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12.w,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4.h,
                children: [
                  Text(
                    strings.homeGreeting(name),
                    style: AppTextStyles.authTitle(
                      context,
                    ).copyWith(fontSize: 26.sp),
                  ),
                  Text(
                    strings.homeSubtitle,
                    style: AppTextStyles.cardDescription(context),
                  ),
                ],
              ),
            ),
            const CartBadgeButton(),
          ],
        );
      },
    );
  }
}
