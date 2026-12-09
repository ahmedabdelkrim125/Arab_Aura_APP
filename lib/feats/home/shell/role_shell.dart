import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/network/api_endpoints.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import '../../admin/data/logic/admin_role_play_controller.dart';
import 'home_colors.dart';
import 'nav_tab.dart';
import 'role_tabs.dart';
import 'shell_scope.dart';

class RoleShell extends StatefulWidget {
  final List<NavTab> tabs;

  const RoleShell({super.key, required this.tabs});

  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> {
  final AdminRolePlayController _rolePlay = getIt<AdminRolePlayController>();
  int _index = 0;
  final Set<int> _visited = {0};
  String? _lastRole;

  @override
  void initState() {
    super.initState();
    _lastRole = _rolePlay.activeRole;
    _rolePlay.addListener(_onRolePlayChanged);
  }

  @override
  void dispose() {
    _rolePlay.removeListener(_onRolePlayChanged);
    super.dispose();
  }

  void _onRolePlayChanged() {
    if (!mounted) return;
    if (_rolePlay.activeRole != _lastRole) {
      _lastRole = _rolePlay.activeRole;
      setState(() {
        _index = 0;
        _visited
          ..clear()
          ..add(0);
      });
    } else {
      setState(() {});
    }
  }

  void _select(int index) {
    if (index == _index) return;
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.selectionClick();
    setState(() {
      _index = index;
      _visited.add(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeTabs = _rolePlay.isOriginalAdmin
        ? RoleTabs.forRole(_rolePlay.activeRole)
        : widget.tabs;
    final safeIndex = _index >= activeTabs.length ? 0 : _index;

    return ShellScope(
      selectTab: _select,
      child: Scaffold(
        // Tabs like Explore manage the keyboard themselves; resizing here would
        // push the bottom bar above the keyboard.
        resizeToAvoidBottomInset: false,
        body: IndexedStack(
          index: safeIndex,
          children: [
            for (var i = 0; i < activeTabs.length; i++)
              _visited.contains(i)
                  ? _TabTransition(
                      key: ValueKey<String>(
                        '${_rolePlay.isOriginalAdmin ? _rolePlay.activeRole : 'user'}-$i',
                      ),
                      active: i == safeIndex,
                      child: Builder(builder: activeTabs[i].page),
                    )
                  : const SizedBox.shrink(),
          ],
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_rolePlay.isOriginalAdmin)
              Padding(
                padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 6.h),
                child: _AdminRolePlayBar(controller: _rolePlay),
              ),
            _BottomBar(tabs: activeTabs, current: safeIndex, onTap: _select),
          ],
        ),
      ),
    );
  }
}

class _AdminRolePlayBar extends StatelessWidget {
  final AdminRolePlayController controller;

  const _AdminRolePlayBar({required this.controller});

  String _label(AppStrings s, String role) {
    return switch (role) {
      ApiRoles.admin => s.roleAdminTitle,
      ApiRoles.customer => s.roleCustomerTitle,
      ApiRoles.seller => s.roleMerchantTitle,
      ApiRoles.collector => s.roleCollectorTitle,
      ApiRoles.driver => s.roleCourierTitle,
      _ => role,
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: palette.card.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: palette.brand.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: 6.w,
          children: [
            Icon(SolarIconsBold.shieldUser, size: 16.r, color: palette.brand),
            for (final role in AdminRolePlayController.allRoles)
              GestureDetector(
                onTap: () => controller.switchRole(role),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    gradient: controller.activeRole == role
                        ? palette.primaryGradient
                        : null,
                    color: controller.activeRole == role
                        ? null
                        : palette.fieldFill,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Text(
                    _label(strings, role),
                    style: AppTextStyles.caption(context).copyWith(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: controller.activeRole == role
                          ? palette.onPrimary
                          : palette.text,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TabTransition extends StatefulWidget {
  final bool active;
  final Widget child;

  const _TabTransition({super.key, required this.active, required this.child});

  @override
  State<_TabTransition> createState() => _TabTransitionState();
}

class _TabTransitionState extends State<_TabTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.03),
    end: Offset.zero,
  ).animate(_curve);

  @override
  void initState() {
    super.initState();
    if (widget.active) _controller.forward(from: 0);
  }

  @override
  void didUpdateWidget(covariant _TabTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HeroMode(
      enabled: widget.active,
      child: FadeTransition(
        opacity: _curve,
        child: SlideTransition(position: _slide, child: widget.child),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final List<NavTab> tabs;
  final int current;
  final ValueChanged<int> onTap;

  const _BottomBar({
    required this.tabs,
    required this.current,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final radius = 24.r;
    final count = tabs.length;
    final indicatorX = count < 2 ? 0.0 : -1 + 2 * current / (count - 1);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.border,
        borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(1, 1, 1, 0),
        child: ClipRRect(
          borderRadius: BorderRadius.vertical(top: Radius.circular(radius - 1)),
          child: ColoredBox(
            color: palette.card,
            child: SafeArea(
              top: false,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AnimatedAlign(
                      duration: const Duration(milliseconds: 380),
                      curve: Curves.easeOutBack,
                      alignment: AlignmentDirectional(indicatorX, -1),
                      child: FractionallySizedBox(
                        widthFactor: 1 / count,
                        heightFactor: 1,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: Container(
                            width: 28.w,
                            height: 3.h,
                            decoration: BoxDecoration(
                              gradient: palette.primaryGradient,
                              borderRadius: BorderRadius.vertical(
                                bottom: Radius.circular(3.r),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: 10.h, bottom: 8.h),
                    child: Row(
                      children: [
                        for (var i = 0; i < count; i++)
                          Expanded(
                            child: _BarItem(
                              tab: tabs[i],
                              selected: i == current,
                              onTap: () => onTap(i),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  final NavTab tab;
  final bool selected;
  final VoidCallback onTap;

  const _BarItem({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final iconColor = selected ? palette.onPrimary : palette.textSecondary;
    final labelColor = selected ? palette.brand : palette.textSecondary;

    return InkResponse(
      onTap: onTap,
      radius: 36.r,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 4.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 4.h,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
              decoration: BoxDecoration(
                gradient: selected ? palette.primaryGradient : null,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: AnimatedScale(
                scale: selected ? 1.12 : 1,
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutBack,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  switchInCurve: Curves.easeOut,
                  child: Icon(
                    selected ? tab.activeIcon : tab.icon,
                    key: ValueKey<bool>(selected),
                    size: 24.r,
                    color: iconColor,
                  ),
                ),
              ),
            ),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              style: AppTextStyles.caption(context).copyWith(
                fontSize: 12.sp,
                color: labelColor,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
              child: Text(
                tab.label(strings),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
