import '../../domain/repositories/settings_repository.dart';
import '../datasources/local_data_source.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final LocalDataSource _local;

  SettingsRepositoryImpl(this._local);

  @override
  Future<bool> isDarkMode() => _local.isDarkMode();

  @override
  Future<void> setDarkMode(bool value) => _local.setDarkMode(value);

  @override
  Future<int> getYearlyGoal() => _local.getYearlyGoal();

  @override
  Future<void> setYearlyGoal(int goal) => _local.setYearlyGoal(goal);

  @override
  Future<bool> isSeeded() => _local.isSeeded();

  @override
  Future<void> setSeeded(bool value) => _local.setSeeded(value);
}
