import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/movie_model.dart';
import '../models/snack_item_model.dart';
import '../models/snack_order_model.dart';

class LocalDataSource {
  static const _moviesKey = 'cinebox_movies_v2';
  static const _snacksKey = 'cinebox_snacks_v2';
  static const _ordersKey = 'cinebox_orders_v1';
  static const _darkModeKey = 'cinebox_dark_mode';
  static const _yearlyGoalKey = 'cinebox_yearly_goal';
  static const _seededKey = 'cinebox_seeded_v1';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  // Movies
  Future<List<MovieModel>> getMovies() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_moviesKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => MovieModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveMovies(List<MovieModel> movies) async {
    final prefs = await _prefs;
    final json = jsonEncode(movies.map((m) => m.toJson()).toList());
    await prefs.setString(_moviesKey, json);
  }

  // Snacks
  Future<List<SnackItemModel>> getSnackItems() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_snacksKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => SnackItemModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveSnackItems(List<SnackItemModel> items) async {
    final prefs = await _prefs;
    final json = jsonEncode(items.map((s) => s.toJson()).toList());
    await prefs.setString(_snacksKey, json);
  }

  // Orders
  Future<List<SnackOrderModel>> getOrders() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_ordersKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => SnackOrderModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveOrders(List<SnackOrderModel> orders) async {
    final prefs = await _prefs;
    final json = jsonEncode(orders.map((o) => o.toJson()).toList());
    await prefs.setString(_ordersKey, json);
  }

  Future<void> clearOrders() async {
    final prefs = await _prefs;
    await prefs.remove(_ordersKey);
  }

  // Settings
  Future<bool> isDarkMode() async {
    final prefs = await _prefs;
    return prefs.getBool(_darkModeKey) ?? true;
  }

  Future<void> setDarkMode(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_darkModeKey, value);
  }

  Future<int> getYearlyGoal() async {
    final prefs = await _prefs;
    return prefs.getInt(_yearlyGoalKey) ?? 24;
  }

  Future<void> setYearlyGoal(int goal) async {
    final prefs = await _prefs;
    await prefs.setInt(_yearlyGoalKey, goal);
  }

  Future<bool> isSeeded() async {
    final prefs = await _prefs;
    return prefs.getBool(_seededKey) ?? false;
  }

  Future<void> setSeeded(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_seededKey, value);
  }

  // Reset / export
  Future<void> resetAll() async {
    final prefs = await _prefs;
    await prefs.remove(_moviesKey);
    await prefs.remove(_snacksKey);
    await prefs.remove(_ordersKey);
    await prefs.remove(_seededKey);
  }

  Future<String> exportMoviesJson() async {
    final movies = await getMovies();
    return jsonEncode(movies.map((m) => m.toJson()).toList());
  }
}
