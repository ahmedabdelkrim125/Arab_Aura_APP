import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/routing/app_routes.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:solar_icons/solar_icons.dart';
import '../ai/widgets/ai_visual_search_sheet.dart';
import '../home/shell/home_colors.dart';
import '../products/data/logic/products_cubit.dart';
import '../products/data/logic/products_state.dart';
import '../products/data/models/product_model.dart';
import '../products/widgets/category_tabs.dart';
import '../products/widgets/product_card.dart';
import '../products/widgets/product_card_skeleton.dart';
import '../products/widgets/products_empty_view.dart';
import '../products/widgets/products_error_view.dart';
import 'data/recent_searches_store.dart';
import 'explore_intent.dart';
import 'widgets/explore_search_field.dart';
import 'widgets/recent_searches.dart';

/// The real search experience: search field, recent searches, category
/// filter and paginated results. The Home search bar just opens this tab.
class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProductsCubit>(
      create: (_) => getIt<ProductsCubit>()..load(),
      child: const _ExploreView(),
    );
  }
}

class _ExploreView extends StatefulWidget {
  const _ExploreView();

  @override
  State<_ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<_ExploreView> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  final ScrollController _scroll = ScrollController();
  final ExploreIntent _intent = getIt<ExploreIntent>();
  Timer? _debounce;
  List<String> _recents = const <String>[];

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _intent.addListener(_onIntent);
    _loadRecents();
    // Home may have asked for focus before this tab was ever built.
    _onIntent();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _intent.removeListener(_onIntent);
    _controller.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadRecents() async {
    final recents = await RecentSearchesStore.read();
    if (!mounted) return;
    setState(() => _recents = recents);
  }

  void _onIntent() {
    if (!_intent.consumeFocus()) return;
    // Wait for the tab switch to finish building before taking focus.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.pixels >= position.maxScrollExtent - 320) {
      context.read<ProductsCubit>().loadMore();
    }
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => context.read<ProductsCubit>().search(value),
    );
  }

  Future<void> _remember(String term) async {
    final updated = await RecentSearchesStore.add(term);
    if (!mounted) return;
    setState(() => _recents = updated);
  }

  void _submit(String value) {
    _debounce?.cancel();
    context.read<ProductsCubit>().search(value);
    if (value.trim().isNotEmpty) _remember(value);
    _focus.unfocus();
  }

  void _pickRecent(String term) {
    _debounce?.cancel();
    _controller.value = TextEditingValue(
      text: term,
      selection: TextSelection.collapsed(offset: term.length),
    );
    context.read<ProductsCubit>().search(term);
    _remember(term);
    _focus.unfocus();
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    context.read<ProductsCubit>().search('');
    _focus.requestFocus();
  }

  Future<void> _clearRecents() async {
    await RecentSearchesStore.clear();
    if (!mounted) return;
    setState(() => _recents = const <String>[]);
  }

  void _openProduct(ProductModel product) {
    final query = _controller.text.trim();
    if (query.length >= 2) _remember(query);
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.productDetails, arguments: product);
  }

  SliverGridDelegate get _gridDelegate {
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisSpacing: 14.h,
      crossAxisSpacing: 14.w,
      childAspectRatio: 0.6,
    );
  }

  Widget _results(BuildContext context, ProductsState state) {
    final cubit = context.read<ProductsCubit>();

    if (state.status == ProductsStatus.initial ||
        state.status == ProductsStatus.loading) {
      return SliverGrid(
        gridDelegate: _gridDelegate,
        delegate: SliverChildBuilderDelegate(
          (context, index) => const ProductCardSkeleton(),
          childCount: 6,
        ),
      );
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

    final extra = state.status == ProductsStatus.loadingMore ? 2 : 0;

    return SliverGrid(
      gridDelegate: _gridDelegate,
      delegate: SliverChildBuilderDelegate((context, index) {
        if (index >= state.items.length) return const ProductCardSkeleton();
        final product = state.items[index];
        return ProductCard(
          product: product,
          onTap: () => _openProduct(product),
        );
      }, childCount: state.items.length + extra),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final cubit = context.read<ProductsCubit>();
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: palette.brand,
        backgroundColor: palette.card,
        onRefresh: cubit.refresh,
        child: CustomScrollView(
          controller: _scroll,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 16.h,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          strings.navExplore,
                          style: AppTextStyles.cardTitle(context).copyWith(
                            fontSize: 26.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        IconButton(
                          tooltip: strings.aiVisualSearch,
                          onPressed: () => AiVisualSearchSheet.show(context),
                          icon: Icon(
                            SolarIconsBold.camera,
                            color: palette.brand,
                            size: 24.r,
                          ),
                        ),
                      ],
                    ),
                    ExploreSearchField(
                      controller: _controller,
                      focusNode: _focus,
                      onChanged: _onChanged,
                      onSubmitted: _submit,
                      onClear: _clear,
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: ValueListenableBuilder<TextEditingValue>(
                valueListenable: _controller,
                builder: (context, value, _) {
                  if (value.text.trim().isNotEmpty || _recents.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return RecentSearches(
                    terms: _recents,
                    onSelected: _pickRecent,
                    onClear: _clearRecents,
                  );
                },
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 44.h,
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
            SliverToBoxAdapter(
              child: BlocBuilder<ProductsCubit, ProductsState>(
                buildWhen: (previous, current) =>
                    previous.query != current.query,
                builder: (context, state) => Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 12.h),
                  child: Text(
                    state.query.isEmpty
                        ? strings.browseAllProducts
                        : strings.searchResultsFor(state.query),
                    style: AppTextStyles.cardTitle(
                      context,
                    ).copyWith(fontSize: 15.sp, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h + keyboard),
              sliver: BlocBuilder<ProductsCubit, ProductsState>(
                builder: (context, state) => _results(context, state),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
