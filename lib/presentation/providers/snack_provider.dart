import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/snack_repository_impl.dart';
import '../../domain/entities/snack_item.dart';
import '../../domain/entities/snack_order.dart';
import '../../domain/repositories/snack_repository.dart';
import 'movie_provider.dart';

final snackRepositoryProvider = Provider<SnackRepository>((ref) {
  return SnackRepositoryImpl(ref.watch(localDataSourceProvider));
});

// Snack items
final snackItemsProvider =
    AsyncNotifierProvider<SnackItemsNotifier, List<SnackItem>>(
        SnackItemsNotifier.new);

class SnackItemsNotifier extends AsyncNotifier<List<SnackItem>> {
  @override
  Future<List<SnackItem>> build() async {
    return await ref.watch(snackRepositoryProvider).getSnackItems();
  }

  Future<void> addItem(SnackItem item) async {
    await ref.read(snackRepositoryProvider).addSnackItem(item);
    final List<SnackItem> items = [item, ...(state.value ?? <SnackItem>[])];
    state = AsyncData(items);
  }

  Future<void> updateItem(SnackItem item) async {
    await ref.read(snackRepositoryProvider).updateSnackItem(item);
    final List<SnackItem> items = (state.value ?? <SnackItem>[])
        .map((s) => s.id == item.id ? item : s)
        .toList();
    state = AsyncData(items);
  }

  Future<void> deleteItem(String id) async {
    await ref.read(snackRepositoryProvider).deleteSnackItem(id);
    final List<SnackItem> items = (state.value ?? <SnackItem>[])
        .where((s) => s.id != id)
        .toList();
    state = AsyncData(items);
  }

  Future<void> adjustStock(String id, int delta) async {
    final List<SnackItem> items = [...(state.value ?? <SnackItem>[])];
    final idx = items.indexWhere((s) => s.id == id);
    if (idx != -1) {
      final newStock = (items[idx].stock + delta).clamp(0, 9999);
      final updated = items[idx].copyWith(stock: newStock);
      items[idx] = updated;
      await ref.read(snackRepositoryProvider).updateSnackItem(updated);
      state = AsyncData(items);
    }
  }

  Future<void> updateItemImage(String id, String? imagePath) async {
    final List<SnackItem> items = [...(state.value ?? <SnackItem>[])];
    final idx = items.indexWhere((s) => s.id == id);
    if (idx != -1) {
      final updated = items[idx].copyWith(customImagePath: imagePath);
      items[idx] = updated;
      await ref.read(snackRepositoryProvider).updateSnackItem(updated);
      state = AsyncData(items);
    }
  }
}

// Cart
class CartState {
  final Map<String, int> quantities;
  const CartState({this.quantities = const {}});

  int getQty(String id) => quantities[id] ?? 0;
  int get totalItems => quantities.values.fold(0, (a, b) => a + b);

  CartState copyWith({Map<String, int>? quantities}) {
    return CartState(quantities: quantities ?? this.quantities);
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier();
});

class CartNotifier extends StateNotifier<CartState> {
  CartNotifier() : super(const CartState());

  void add(String id) {
    final qty = {...state.quantities};
    qty[id] = (qty[id] ?? 0) + 1;
    state = state.copyWith(quantities: qty);
  }

  void remove(String id) {
    final qty = {...state.quantities};
    if ((qty[id] ?? 0) <= 1) {
      qty.remove(id);
    } else {
      qty[id] = qty[id]! - 1;
    }
    state = state.copyWith(quantities: qty);
  }

  void clear() {
    state = const CartState();
  }

  List<CartItem> buildCartItems(List<SnackItem> allItems) {
    return state.quantities.entries
        .map((e) {
          final item = allItems.where((s) => s.id == e.key).firstOrNull;
          if (item == null) return null;
          return CartItem(item: item, quantity: e.value);
        })
        .whereType<CartItem>()
        .toList();
  }
}

// Orders
final snackOrdersProvider =
    AsyncNotifierProvider<SnackOrdersNotifier, List<SnackOrder>>(
        SnackOrdersNotifier.new);

class SnackOrdersNotifier extends AsyncNotifier<List<SnackOrder>> {
  @override
  Future<List<SnackOrder>> build() async {
    return await ref.watch(snackRepositoryProvider).getOrders();
  }

  Future<void> addOrder(SnackOrder order) async {
    await ref.read(snackRepositoryProvider).saveOrder(order);
    state = AsyncData([order, ...(state.value ?? [])]);
  }

  Future<void> clearAll() async {
    await ref.read(snackRepositoryProvider).clearOrders();
    state = const AsyncData([]);
  }
}
