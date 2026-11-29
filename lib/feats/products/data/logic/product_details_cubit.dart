import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/product_model.dart';
import '../models/product_options.dart';
import '../repo/products_repo.dart';
import 'product_details_state.dart';

class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  ProductDetailsCubit(this._repo, ProductModel product)
    : super(ProductDetailsState(product: product));

  final ProductsRepo _repo;

  Future<void> load() async {
    emit(state.copyWith(status: ProductDetailsStatus.loading));
    final result = await _repo.getProduct(state.product.id);
    if (isClosed) return;
    result.fold<void>(
      (failure) => emit(
        state.copyWith(status: ProductDetailsStatus.failed, failure: failure),
      ),
      (fetched) {
        final merged = state.product.mergeWith(fetched);
        // The option lists may have changed (fallback -> real API values), so
        // drop a selection that no longer exists and keep quantity in range.
        final sizeGone =
            state.selectedSize != null &&
            !merged.sizeOptions.contains(state.selectedSize);
        final colorGone =
            state.selectedColor != null &&
            !merged.colorOptions.any((c) => c.value == state.selectedColor);
        final maxQty = merged.maxOrderQuantity;
        emit(
          state.copyWith(
            status: ProductDetailsStatus.loaded,
            product: merged,
            clearSize: sizeGone,
            clearColor: colorGone,
            quantity: state.quantity > maxQty ? maxQty : state.quantity,
          ),
        );
      },
    );
  }

  void selectSize(String size) => emit(state.copyWith(selectedSize: size));

  void selectColor(String color) => emit(state.copyWith(selectedColor: color));

  void increment() {
    if (state.canIncrement) emit(state.copyWith(quantity: state.quantity + 1));
  }

  void decrement() {
    if (state.canDecrement) emit(state.copyWith(quantity: state.quantity - 1));
  }
}
