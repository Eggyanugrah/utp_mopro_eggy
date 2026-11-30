import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../domain/repositories/settings_repository.dart';
import 'movie_provider.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepositoryImpl(ref.watch(localDataSourceProvider));
});

final themeProvider =
    AsyncNotifierProvider<ThemeNotifier, bool>(ThemeNotifier.new);

class ThemeNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    return await ref.watch(settingsRepositoryProvider).isDarkMode();
  }

  Future<void> toggle() async {
    final current = state.value ?? true;
    await ref.read(settingsRepositoryProvider).setDarkMode(!current);
    state = AsyncData(!current);
  }
}

final yearlyGoalProvider =
    AsyncNotifierProvider<YearlyGoalNotifier, int>(YearlyGoalNotifier.new);

class YearlyGoalNotifier extends AsyncNotifier<int> {
  @override
  Future<int> build() async {
    return await ref.watch(settingsRepositoryProvider).getYearlyGoal();
  }

  Future<void> setGoal(int goal) async {
    await ref.read(settingsRepositoryProvider).setYearlyGoal(goal);
    state = AsyncData(goal);
  }
}
