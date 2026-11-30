import '../../domain/entities/snack_item.dart';

class SnackItemModel extends SnackItem {
  const SnackItemModel({
    required super.id,
    required super.name,
    required super.category,
    required super.size,
    required super.price,
    super.stock = 20,
    required super.emoji,
    required super.popular,
    required super.description,
    super.customImagePath,
  });

  factory SnackItemModel.fromJson(Map<String, dynamic> json) {
    return SnackItemModel(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      size: json['size'] as String,
      price: json['price'] as int,
      stock: (json['stock'] as int?) ?? 20,
      emoji: json['emoji'] as String,
      popular: json['popular'] as bool? ?? false,
      description: json['description'] as String? ?? '',
      customImagePath: json['customImagePath'] as String?,
    );
  }

  factory SnackItemModel.fromData(Map<String, dynamic> data) {
    return SnackItemModel(
      id: data['id'] as String,
      name: data['name'] as String,
      category: data['category'] as String,
      size: data['size'] as String,
      price: data['price'] as int,
      stock: (data['stock'] as int?) ?? 20,
      emoji: data['emoji'] as String,
      popular: data['popular'] as bool? ?? false,
      description: data['description'] as String? ?? '',
      customImagePath: data['customImagePath'] as String?,
    );
  }

  factory SnackItemModel.fromEntity(SnackItem item) {
    return SnackItemModel(
      id: item.id,
      name: item.name,
      category: item.category,
      size: item.size,
      price: item.price,
      stock: item.stock,
      emoji: item.emoji,
      popular: item.popular,
      description: item.description,
      customImagePath: item.customImagePath,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'size': size,
      'price': price,
      'stock': stock,
      'emoji': emoji,
      'popular': popular,
      'description': description,
      'customImagePath': customImagePath,
    };
  }
}
