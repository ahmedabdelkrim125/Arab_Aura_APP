import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import '../../explore/explore_page.dart';
import '../pages/customer_home_page.dart';
import '../pages/profile_page.dart';
import '../pages/tab_placeholder_page.dart';
import 'nav_tab.dart';

class RoleTabs {
  RoleTabs._();

  static List<NavTab> customer() => [
    _tab(
      SolarIconsOutline.home2,
      SolarIconsBold.home2,
      (s) => s.navHome,
      page: (_) => const CustomerHomePage(),
    ),
    _tab(
      SolarIconsOutline.magnifier,
      SolarIconsBold.magnifier,
      (s) => s.navExplore,
      page: (_) => const ExplorePage(),
    ),
    _tab(
      SolarIconsOutline.cartLarge2,
      SolarIconsBold.cartLarge2,
      (s) => s.navCart,
    ),
    _tab(
      SolarIconsOutline.billList,
      SolarIconsBold.billList,
      (s) => s.navOrders,
    ),
    _profile(),
  ];

  static List<NavTab> merchant() => [
    _tab(SolarIconsOutline.widget, SolarIconsBold.widget, (s) => s.navHome),
    _tab(
      SolarIconsOutline.billList,
      SolarIconsBold.billList,
      (s) => s.navOrders,
    ),
    _tab(SolarIconsOutline.box, SolarIconsBold.box, (s) => s.navProducts),
    _profile(),
  ];

  static List<NavTab> courier() => [
    _tab(
      SolarIconsOutline.delivery,
      SolarIconsBold.delivery,
      (s) => s.navDeliveries,
    ),
    _tab(SolarIconsOutline.map, SolarIconsBold.map, (s) => s.navMap),
    _tab(SolarIconsOutline.wallet, SolarIconsBold.wallet, (s) => s.navWallet),
    _profile(),
  ];

  static NavTab _tab(
    IconData icon,
    IconData activeIcon,
    String Function(AppStrings strings) label, {
    WidgetBuilder? page,
  }) {
    return NavTab(
      icon: icon,
      activeIcon: activeIcon,
      label: label,
      page: page ?? (_) => TabPlaceholderPage(icon: activeIcon, title: label),
    );
  }

  static NavTab _profile() {
    return NavTab(
      icon: SolarIconsOutline.userRounded,
      activeIcon: SolarIconsBold.userRounded,
      label: (s) => s.navProfile,
      page: (_) => const ProfilePage(),
    );
  }
}
