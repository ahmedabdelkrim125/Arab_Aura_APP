import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/routing/app_routes.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import '../../cart/data/logic/cart_cubit.dart';
import '../../products/data/logic/products_cubit.dart';
import '../../products/data/logic/products_state.dart';
import '../../products/widgets/category_tabs.dart';
import '../../products/widgets/product_card.dart';
import '../../products/widgets/product_card_skeleton.dart';
import '../../products/widgets/products_empty_view.dart';
import '../../products/widgets/products_error_view.dart';
import '../../explore/explore_intent.dart';
import '../../explore/widgets/search_launcher.dart';
import '../shell/home_colors.dart';
import '../shell/shell_scope.dart';
import '../widgets/home_header.dart';

class CustomerHomePage extends StatelessWidget {
  const CustomerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProductsCubit>(
      create: (_) => getIt<ProductsCubit>()..load(),
      child: const _CustomerHomeView(),
    );
  }
}

class _CustomerHomeView extends StatefulWidget {
  const _CustomerHomeView();

  @override
  State<_CustomerHomeView> createState() => _CustomerHomeViewState();
}

class _CustomerHomeViewState extends State<_CustomerHomeView> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    getIt<CartCubit>().load();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.pixels >= position.maxScrollExtent - 320) {
      context.read<ProductsCubit>().loadMore();
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _openExplore(BuildContext context) {
    ShellScope.maybeOf(context)?.selectTab(customerExploreTab);
    getIt<ExploreIntent>().requestFocus();
  }

  SliverGridDelegate get _gridDelegate {
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisSpacing: 14.h,
      crossAxisSpacing: 14.w,
      childAspectRatio: 0.6,
    );
  }

  Widget _skeletons(int count) {
    return SliverGrid(
      gridDelegate: _gridDelegate,
      delegate: SliverChildBuilderDelegate(
        (context, index) => const ProductCardSkeleton(),
        childCount: count,
      ),
    );
  }

  Widget _body(BuildContext context, ProductsState state) {
    final cubit = context.read<ProductsCubit>();

    if (state.status == ProductsStatus.initial ||
        state.status == ProductsStatus.loading) {
      return _skeletons(6);
    }

    if (state.status == ProductsStatus.failure && state.failure != null) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: ProductsErrorView(failure: state.failure!, onRetry: cubit.retry),
      );
    }

    if (state.items.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: ProductsEmptyView(),
      );
    }

    final loadingMore = state.status == ProductsStatus.loadingMore;
    final extra = loadingMore ? 2 : 0;

    return SliverGrid(
      gridDelegate: _gridDelegate,
      delegate: SliverChildBuilderDelegate((context, index) {
        if (index >= state.items.length) return const ProductCardSkeleton();
        final product = state.items[index];
        return ProductCard(
          product: product,
          onTap: () => Navigator.of(
            context,
          ).pushNamed(AppRoutes.productDetails, arguments: product),
        );
      }, childCount: state.items.length + extra),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final cubit = context.read<ProductsCubit>();

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: palette.brand,
        backgroundColor: palette.card,
        onRefresh: cubit.refresh,
        child: CustomScrollView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 16.h),
              sliver: const SliverToBoxAdapter(child: HomeHeader()),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
              sliver: SliverToBoxAdapter(
                child: SearchLauncher(onTap: () => _openExplore(context)),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _PinnedTabsDelegate(
                height: 60.h,
                color: palette.background,
                child: BlocBuilder<ProductsCubit, ProductsState>(
                  buildWhen: (previous, current) =>
                      previous.categories != current.categories ||
                      previous.category != current.category,
                  builder: (context, state) => CategoryTabs(
                    categories: state.categories,
                    selected: state.category,
                    onSelected: cubit.selectCategory,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 24.h),
              sliver: BlocBuilder<ProductsCubit, ProductsState>(
                builder: (context, state) => _body(context, state),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinnedTabsDelegate extends SliverPersistentHeaderDelegate {
  final double height;
  final Color color;
  final Widget child;

  _PinnedTabsDelegate({
    required this.height,
    required this.color,
    required this.child,
  });

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return ColoredBox(
      color: color,
      child: Align(
        alignment: Alignment.center,
        child: SizedBox(height: 44.h, child: child),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedTabsDelegate oldDelegate) => true;
}
