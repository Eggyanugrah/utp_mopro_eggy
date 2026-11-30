abstract class SettingsRepository {
  Future<bool> isDarkMode();
  Future<void> setDarkMode(bool value);
  Future<int> getYearlyGoal();
  Future<void> setYearlyGoal(int goal);
  Future<bool> isSeeded();
  Future<void> setSeeded(bool value);
}
