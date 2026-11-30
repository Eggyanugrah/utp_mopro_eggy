import 'snack_item.dart';

class CartItem {
  final SnackItem item;
  final int quantity;

  const CartItem({required this.item, required this.quantity});

  CartItem copyWith({SnackItem? item, int? quantity}) {
    return CartItem(item: item ?? this.item, quantity: quantity ?? this.quantity);
  }

  int get subtotal => item.price * quantity;
}

class SnackOrder {
  final String id;
  final String code;
  final DateTime createdAt;
  final String movieTitle;
  final String cinemaLabel;
  final List<CartItem> items;
  final int totalPrice;

  const SnackOrder({
    required this.id,
    required this.code,
    required this.createdAt,
    required this.movieTitle,
    required this.cinemaLabel,
    required this.items,
    required this.totalPrice,
  });
}
