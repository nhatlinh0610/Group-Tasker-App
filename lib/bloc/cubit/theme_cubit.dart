import '../../../index.dart';

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit() : super(ThemeState(isDarkMode: false)) {
    loadTheme();
  }

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDarkMode = prefs.getBool('isDarkMode') ?? false;
    emit(state.copyWith(isDarkMode: isDarkMode));
  }

  Future<void> toggleTheme() async {
    final newDarkMode = !state.isDarkMode;
    emit(state.copyWith(isDarkMode: newDarkMode));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', newDarkMode);
  }

  ThemeData get theme =>
      state.isDarkMode ? AppTheme.darkTheme : AppTheme.lightTheme;
}
