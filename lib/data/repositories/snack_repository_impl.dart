import '../../core/constants/snack_data.dart';
import '../../domain/entities/snack_item.dart';
import '../../domain/entities/snack_order.dart';
import '../../domain/repositories/snack_repository.dart';
import '../datasources/local_data_source.dart';
import '../models/snack_item_model.dart';
import '../models/snack_order_model.dart';

class SnackRepositoryImpl implements SnackRepository {
  final LocalDataSource _local;

  SnackRepositoryImpl(this._local);

  @override
  Future<List<SnackItem>> getSnackItems() async {
    final stored = await _local.getSnackItems();
    if (stored.isEmpty) {
      final initial =
          kInitialSnacksData.map((d) => SnackItemModel.fromData(d)).toList();
      await _local.saveSnackItems(initial);
      return List<SnackItem>.from(initial);
    }
    return List<SnackItem>.from(stored);
  }

  @override
  Future<void> addSnackItem(SnackItem item) async {
    final items = await _local.getSnackItems();
    items.insert(0, SnackItemModel.fromEntity(item));
    await _local.saveSnackItems(items);
  }

  @override
  Future<void> updateSnackItem(SnackItem item) async {
    final items = await _local.getSnackItems();
    final idx = items.indexWhere((s) => s.id == item.id);
    if (idx != -1) {
      items[idx] = SnackItemModel.fromEntity(item);
      await _local.saveSnackItems(items);
    }
  }

  @override
  Future<void> deleteSnackItem(String id) async {
    final items = await _local.getSnackItems();
    items.removeWhere((s) => s.id == id);
    await _local.saveSnackItems(items);
  }

  @override
  Future<List<SnackOrder>> getOrders() async {
    return List<SnackOrder>.from(await _local.getOrders());
  }

  @override
  Future<void> saveOrder(SnackOrder order) async {
    final orders = await _local.getOrders();
    orders.insert(0, SnackOrderModel.fromEntity(order));
    await _local.saveOrders(orders);
  }

  @override
  Future<void> clearOrders() async {
    await _local.clearOrders();
  }
}
