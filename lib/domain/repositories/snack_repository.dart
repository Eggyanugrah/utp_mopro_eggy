import '../entities/snack_item.dart';
import '../entities/snack_order.dart';

abstract class SnackRepository {
  Future<List<SnackItem>> getSnackItems();
  Future<void> addSnackItem(SnackItem item);
  Future<void> updateSnackItem(SnackItem item);
  Future<void> deleteSnackItem(String id);
  Future<List<SnackOrder>> getOrders();
  Future<void> saveOrder(SnackOrder order);
  Future<void> clearOrders();
}
