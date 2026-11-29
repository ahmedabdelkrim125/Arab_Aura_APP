import '../../../../core/errors/failure.dart';
import '../models/product_model.dart';

enum ProductDetailsStatus { loading, loaded, failed }

class ProductDetailsState {
  const ProductDetailsState({
    required this.product,
    this.status = ProductDetailsStatus.loading,
    this.failure,
  });

  final ProductModel product;
  final ProductDetailsStatus status;
  final Failure? failure;

  ProductDetailsState copyWith({
    ProductModel? product,
    ProductDetailsStatus? status,
    Failure? failure,
  }) {
    return ProductDetailsState(
      product: product ?? this.product,
      status: status ?? this.status,
      failure: failure ?? this.failure,
    );
  }
}
