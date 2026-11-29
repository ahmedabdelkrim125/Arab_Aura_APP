import '../../../../core/errors/failure.dart';
import '../models/product_model.dart';
import '../models/product_options.dart';

enum ProductDetailsStatus { loading, loaded, failed }

class ProductDetailsState {
  const ProductDetailsState({
    required this.product,
    this.status = ProductDetailsStatus.loading,
    this.failure,
    this.selectedSize,
    this.selectedColor,
    this.quantity = 1,
  });

  final ProductModel product;
  final ProductDetailsStatus status;
  final Failure? failure;
  final String? selectedSize;
  final String? selectedColor;
  final int quantity;

  bool get hasSize => selectedSize != null;
  bool get hasColor => selectedColor != null;
  bool get canIncrement => quantity < product.maxOrderQuantity;
  bool get canDecrement => quantity > 1;
  num get total => product.price * quantity;

  ProductDetailsState copyWith({
    ProductModel? product,
    ProductDetailsStatus? status,
    Failure? failure,
    String? selectedSize,
    String? selectedColor,
    int? quantity,
    bool clearSize = false,
    bool clearColor = false,
  }) {
    return ProductDetailsState(
      product: product ?? this.product,
      status: status ?? this.status,
      failure: failure ?? this.failure,
      selectedSize: clearSize ? null : (selectedSize ?? this.selectedSize),
      selectedColor: clearColor ? null : (selectedColor ?? this.selectedColor),
      quantity: quantity ?? this.quantity,
    );
  }
}
