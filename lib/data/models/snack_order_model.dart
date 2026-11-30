import 'dart:convert';
import '../../domain/entities/snack_item.dart';
import '../../domain/entities/snack_order.dart';
import 'snack_item_model.dart';

class SnackOrderModel extends SnackOrder {
  const SnackOrderModel({
    required super.id,
    required super.code,
    required super.createdAt,
    required super.movieTitle,
    required super.cinemaLabel,
    required super.items,
    required super.totalPrice,
  });

  factory SnackOrderModel.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List).map((e) {
      final itemData = e['item'] as Map<String, dynamic>;
      return CartItem(
        item: SnackItemModel.fromJson(itemData),
        quantity: e['quantity'] as int,
      );
    }).toList();
    return SnackOrderModel(
      id: json['id'] as String,
      code: json['code'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      movieTitle: json['movieTitle'] as String,
      cinemaLabel: json['cinemaLabel'] as String,
      items: items,
      totalPrice: json['totalPrice'] as int,
    );
  }

  factory SnackOrderModel.fromEntity(SnackOrder order) {
    return SnackOrderModel(
      id: order.id,
      code: order.code,
      createdAt: order.createdAt,
      movieTitle: order.movieTitle,
      cinemaLabel: order.cinemaLabel,
      items: order.items,
      totalPrice: order.totalPrice,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'createdAt': createdAt.toIso8601String(),
      'movieTitle': movieTitle,
      'cinemaLabel': cinemaLabel,
      'items': items.map((ci) => {
        'item': SnackItemModel.fromEntity(ci.item).toJson(),
        'quantity': ci.quantity,
      }).toList(),
      'totalPrice': totalPrice,
    };
  }

  String toJsonString() => jsonEncode(toJson());
}
