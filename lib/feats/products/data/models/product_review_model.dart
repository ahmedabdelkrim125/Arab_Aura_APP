class ProductReviewModel {
  const ProductReviewModel({
    required this.id,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.sizeBought,
    required this.createdAt,
  });

  factory ProductReviewModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'];
    final userName = user is Map
        ? (user['name'] ?? user['username'] ?? 'Customer').toString()
        : (json['userName'] ?? user ?? 'Customer').toString();

    return ProductReviewModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      userName: userName,
      rating: ((json['rating'] as num?) ?? 5).toInt(),
      comment: (json['comment'] ?? '').toString(),
      sizeBought: (json['sizeBought'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()),
    );
  }

  final String id;
  final String userName;
  final int rating;
  final String comment;
  final String sizeBought;
  final DateTime? createdAt;
}
