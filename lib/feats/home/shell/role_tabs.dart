import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/network/api_endpoints.dart';

import '../../admin/pages/admin_management_page.dart';
import '../../admin/pages/admin_overview_page.dart';
import '../../admin/pages/admin_users_page.dart';
import '../../cart/cart_page.dart';
import '../../collector/pages/collector_hubs_page.dart';
import '../../collector/pages/collector_map_page.dart';
import '../../collector/pages/collector_orders_page.dart';
import '../../driver/pages/driver_deliveries_page.dart';
import '../../driver/pages/driver_map_page.dart';
import '../../explore/explore_page.dart';
import '../../orders/pages/customer_orders_page.dart';
import '../../seller/pages/seller_dashboard_page.dart';
import '../../seller/pages/seller_orders_page.dart';
import '../../seller/pages/seller_products_page.dart';
import '../../wallet/pages/wallet_page.dart';
import '../pages/customer_home_page.dart';
import '../pages/profile_page.dart';
import 'nav_tab.dart';

class RoleTabs {
  RoleTabs._();

  static List<NavTab> forRole(String role) {
    return switch (role.toLowerCase()) {
      ApiRoles.seller => merchant(),
      ApiRoles.collector => collector(),
      ApiRoles.driver => courier(),
      ApiRoles.admin => admin(),
      _ => customer(),
    };
  }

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
      page: (_) => const CartPage(),
    ),
    _tab(
      SolarIconsOutline.billList,
      SolarIconsBold.billList,
      (s) => s.navOrders,
      page: (_) => const CustomerOrdersPage(),
    ),
    _profile(),
  ];

  static List<NavTab> merchant() => [
    _tab(
      SolarIconsOutline.widget,
      SolarIconsBold.widget,
      (s) => s.navHome,
      page: (_) => const SellerDashboardPage(),
    ),
    _tab(
      SolarIconsOutline.billList,
      SolarIconsBold.billList,
      (s) => s.navOrders,
      page: (_) => const SellerOrdersPage(),
    ),
    _tab(
      SolarIconsOutline.box,
      SolarIconsBold.box,
      (s) => s.navProducts,
      page: (_) => const SellerProductsPage(),
    ),
    _profile(),
  ];

  static List<NavTab> collector() => [
    _tab(
      SolarIconsOutline.buildings,
      SolarIconsBold.buildings,
      (s) => s.navHubs,
      page: (_) => const CollectorHubsPage(),
    ),
    _tab(
      SolarIconsOutline.boxMinimalistic,
      SolarIconsBold.boxMinimalistic,
      (s) => s.navConsolidate,
      page: (_) => const CollectorOrdersPage(),
    ),
    _tab(
      SolarIconsOutline.map,
      SolarIconsBold.map,
      (s) => s.navMap,
      page: (_) => const CollectorMapPage(),
    ),
    _profile(),
  ];

  static List<NavTab> courier() => [
    _tab(
      SolarIconsOutline.delivery,
      SolarIconsBold.delivery,
      (s) => s.navDeliveries,
      page: (_) => const DriverDeliveriesPage(),
    ),
    _tab(
      SolarIconsOutline.map,
      SolarIconsBold.map,
      (s) => s.navMap,
      page: (_) => const DriverMapPage(),
    ),
    _tab(
      SolarIconsOutline.wallet,
      SolarIconsBold.wallet,
      (s) => s.navWallet,
      page: (_) => const WalletPage(showBack: false),
    ),
    _profile(),
  ];

  static List<NavTab> admin() => [
    _tab(
      SolarIconsOutline.chartSquare,
      SolarIconsBold.chartSquare,
      (s) => s.navOverview,
      page: (_) => const AdminOverviewPage(),
    ),
    _tab(
      SolarIconsOutline.usersGroupRounded,
      SolarIconsBold.usersGroupRounded,
      (s) => s.navUsers,
      page: (_) => const AdminUsersPage(),
    ),
    _tab(
      SolarIconsOutline.settings,
      SolarIconsBold.settings,
      (s) => s.navManagement,
      page: (_) => const AdminManagementPage(),
    ),
    _profile(),
  ];

  static NavTab _tab(
    IconData icon,
    IconData activeIcon,
    String Function(AppStrings strings) label, {
    required WidgetBuilder page,
  }) {
    return NavTab(icon: icon, activeIcon: activeIcon, label: label, page: page);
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
