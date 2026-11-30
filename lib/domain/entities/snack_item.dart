class SnackItem {
  final String id;
  final String name;
  final String category;
  final String size;
  final int price;
  final int stock;
  final String emoji;
  final bool popular;
  final String description;
  final String? customImagePath;

  const SnackItem({
    required this.id,
    required this.name,
    required this.category,
    required this.size,
    required this.price,
    this.stock = 20,
    required this.emoji,
    required this.popular,
    required this.description,
    this.customImagePath,
  });

  SnackItem copyWith({
    String? id,
    String? name,
    String? category,
    String? size,
    int? price,
    int? stock,
    String? emoji,
    bool? popular,
    String? description,
    Object? customImagePath = _sentinel,
  }) {
    return SnackItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      size: size ?? this.size,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      emoji: emoji ?? this.emoji,
      popular: popular ?? this.popular,
      description: description ?? this.description,
      customImagePath: customImagePath == _sentinel
          ? this.customImagePath
          : customImagePath as String?,
    );
  }

  static const _sentinel = Object();
}
