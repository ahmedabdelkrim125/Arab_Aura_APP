import 'dart:async';

import 'package:dio/dio.dart';

import '../../../../core/errors/failure.dart';
import '../models/product_import.dart';
import '../repo/seller_repo.dart';

class ProductImportFailure {
  const ProductImportFailure(this.item, this.failure);

  final ProductImportItem item;
  final Failure failure;
}

/// Snapshot of an import run, emitted after every product.
class ProductImportProgress {
  const ProductImportProgress({
    required this.total,
    this.created = 0,
    this.skipped = 0,
    this.failures = const [],
    this.finished = false,
    this.aborted = false,
  });

  final int total;
  final int created;
  final int skipped;
  final List<ProductImportFailure> failures;
  final bool finished;

  /// True when the run stopped early (e.g. the session expired).
  final bool aborted;

  int get failed => failures.length;
  int get done => created + skipped + failed;
  double get fraction => total == 0 ? 1 : done / total;

  ProductImportProgress copyWith({
    int? created,
    int? skipped,
    List<ProductImportFailure>? failures,
    bool? finished,
    bool? aborted,
  }) {
    return ProductImportProgress(
      total: total,
      created: created ?? this.created,
      skipped: skipped ?? this.skipped,
      failures: failures ?? this.failures,
      finished: finished ?? this.finished,
      aborted: aborted ?? this.aborted,
    );
  }
}

/// Creates many products through `POST /products`, a few at a time.
///
/// * Products whose Arabic title already exists (in the seller's store or
///   earlier in the same file) are skipped, so re-running a file is safe.
/// * Each image URL is checked first; a dead link is replaced by a stable
///   placeholder photo so customers never see a broken tile.
/// * `sizes` / `colors` are sent when present; if the server rejects the
///   request because of them, the product is retried without those fields.
class ProductImporter {
  ProductImporter({required SellerRepo repo, Dio? imageDio})
    : _repo = repo,
      _imageDio =
          imageDio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 6),
              receiveTimeout: const Duration(seconds: 8),
              validateStatus: (s) => s != null && s < 400,
              responseType: ResponseType.bytes,
            ),
          );

  final SellerRepo _repo;

  /// Plain client on purpose: the app-wide one attaches the user's bearer
  /// token, which must not be sent to image hosts.
  final Dio _imageDio;

  Stream<ProductImportProgress> run(
    List<ProductImportItem> items, {
    Set<String> existingTitles = const {},
    int concurrency = 3,
  }) {
    final controller = StreamController<ProductImportProgress>();
    var progress = ProductImportProgress(total: items.length);
    final seen = <String>{...existingTitles};
    var next = 0;
    var abort = false;

    void emit(ProductImportProgress p) {
      progress = p;
      if (!controller.isClosed) controller.add(p);
    }

    Future<void> worker() async {
      while (!abort) {
        final i = next++;
        if (i >= items.length) return;
        final item = items[i];

        if (!seen.add(item.dedupeKey)) {
          emit(progress.copyWith(skipped: progress.skipped + 1));
          continue;
        }

        final image = await _resolveImage(item);
        var result = await _create(item, image, withExtras: true);
        Failure? failure = result;
        if (failure != null &&
            (item.sizes.isNotEmpty || item.colors.isNotEmpty) &&
            (failure.type == FailureType.badRequest ||
                failure.type == FailureType.server)) {
          failure = await _create(item, image, withExtras: false);
        }
        if (failure != null && failure.type == FailureType.tooManyRequests) {
          await Future<void>.delayed(const Duration(seconds: 2));
          failure = await _create(item, image, withExtras: true);
        }

        if (failure == null) {
          emit(progress.copyWith(created: progress.created + 1));
        } else {
          emit(
            progress.copyWith(
              failures: [
                ...progress.failures,
                ProductImportFailure(item, failure),
              ],
            ),
          );
          if (failure.type == FailureType.unauthorized ||
              failure.type == FailureType.forbidden ||
              failure.type == FailureType.noInternet) {
            abort = true;
          }
        }
      }
    }

    () async {
      await Future.wait([for (var w = 0; w < concurrency; w++) worker()]);
      emit(progress.copyWith(finished: true, aborted: abort));
      await controller.close();
    }();

    return controller.stream;
  }

  /// Returns null on success, otherwise the failure.
  Future<Failure?> _create(
    ProductImportItem item,
    String image, {
    required bool withExtras,
  }) async {
    final res = await _repo.createProduct(
      titleAr: item.titleAr,
      titleEn: item.titleEn,
      category: item.category,
      price: item.price,
      oldPrice: item.oldPrice,
      stock: item.stock,
      imageUrl: image,
      descriptionAr: item.descriptionAr,
      sizes: withExtras ? item.sizes : const [],
      colors: withExtras ? item.colors : const [],
    );
    return res.fold((f) => f, (_) => null);
  }

  Future<String> _resolveImage(ProductImportItem item) async {
    final url = item.image;
    if (url.isNotEmpty && await _isReachableImage(url)) return url;
    return _placeholder(item);
  }

  Future<bool> _isReachableImage(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https')) {
      return false;
    }
    try {
      final res = await _imageDio.getUri<List<int>>(
        uri,
        options: Options(headers: const {'Range': 'bytes=0-1023'}),
      );
      final type = res.headers.value('content-type') ?? '';
      return type.startsWith('image/');
    } catch (_) {
      return false;
    }
  }

  static String _placeholder(ProductImportItem item) {
    final seed =
        (item.titleEn.isNotEmpty ? item.titleEn : 'product-${item.index}')
            .toLowerCase()
            .replaceAll(RegExp('[^a-z0-9]+'), '-');
    return 'https://picsum.photos/seed/$seed/600/800';
  }
}
