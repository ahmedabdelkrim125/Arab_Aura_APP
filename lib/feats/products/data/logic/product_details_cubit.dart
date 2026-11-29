import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/product_model.dart';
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
      (fetched) => emit(
        state.copyWith(
          status: ProductDetailsStatus.loaded,
          product: state.product.mergeWith(fetched),
        ),
      ),
    );
  }
}
