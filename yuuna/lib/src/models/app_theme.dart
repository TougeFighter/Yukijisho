import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Holds the app theme keys, colors, builders, and the saved theme choice.
class AppTheme {
  /// Creates a theme controller backed by [preferences].
  AppTheme({
    required this.preferences,
    required this.textTheme,
    required this.onChanged,
  });

  /// Persistent key-value store for the selected theme.
  final Box preferences;

  /// Supplies the active app text theme.
  final TextTheme Function() textTheme;

  /// Called after the theme selection changes.
  final VoidCallback onChanged;

  /// The key of the light theme.
  static const String themeLight = 'light';

  /// The key of the dark theme.
  static const String themeDark = 'dark';

  /// The key of the winter dark blue theme.
  static const String themeWinter = 'winter';

  String? _themeKey;

  /// The currently selected theme key.
  String get themeKey => _themeKey ??= _readThemeKey();

  String _readThemeKey() {
    String? stored = preferences.get('app_theme');
    if (stored != null) {
      return stored;
    }
    bool isDark = preferences.get('is_dark_mode',
        defaultValue:
            WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                Brightness.dark);
    return isDark ? themeDark : themeLight;
  }

  /// Whether the winter dark blue theme is active.
  bool get isWinterTheme => themeKey == themeWinter;

  /// Get whether or not the current theme is dark mode.
  bool get isDarkMode => themeKey != themeLight;

  /// The background color used for surfaces such as search bars.
  Color get themeSurfaceColor => switch (themeKey) {
        themeWinter => const Color(0xFF12263F),
        themeDark => const Color.fromARGB(255, 30, 30, 30),
        _ => const Color.fromARGB(255, 229, 229, 229),
      };

  /// The background color used for app-level backdrops.
  Color get themeBackdropColor => switch (themeKey) {
        themeWinter => const Color(0xFF0A1628),
        themeDark => Colors.black,
        _ => Colors.white,
      };

  /// The accent color used for active and highlighted controls.
  Color get themeAccentColor =>
      isWinterTheme ? const Color(0xFF69C0FF) : Colors.red;

  /// The deep accent color used for labels such as dictionary names.
  Color get themeTagColor =>
      isWinterTheme ? const Color(0xFF1F5C8B) : Colors.red.shade900;

  /// The background color used for cards and list items.
  Color get themeCardColor => switch (themeKey) {
        themeWinter => const Color(0xFF12263F),
        themeDark => const Color(0xFF101010),
        _ => const Color(0xFFF9F9F9),
      };

  /// Set the active theme and notify listeners to apply it.
  Future<void> setTheme(String key) async {
    if (key == themeKey) {
      return;
    }
    await preferences.putAll({
      'app_theme': key,
      'is_dark_mode': key != themeLight,
    });
    _themeKey = key;
    onChanged();
  }

  /// Shows when the current mode is a light theme.
  ThemeData get lightTheme => _buildLightTheme(textTheme());

  /// Shows when the current mode is a dark theme.
  ThemeData get darkTheme =>
      isWinterTheme ? winterTheme : _buildDarkTheme(textTheme());

  /// Shows when the winter dark blue theme is selected.
  ThemeData get winterTheme => _buildWinterTheme(textTheme());

  ThemeData _buildLightTheme(TextTheme textTheme) => ThemeData(
        scaffoldBackgroundColor: Colors.white,
        unselectedWidgetColor: Colors.black54,
        textTheme: textTheme,
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: false,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
        ),
        switchTheme: SwitchThemeData(
          thumbColor: MaterialStateColor.resolveWith((states) {
            return states.contains(MaterialState.selected)
                ? Colors.red
                : Colors.white;
          }),
          trackColor: MaterialStateColor.resolveWith((states) {
            return states.contains(MaterialState.selected)
                ? Colors.red.withOpacity(0.5)
                : Colors.grey;
          }),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: textTheme.labelSmall,
          unselectedLabelStyle: textTheme.labelSmall,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          backgroundColor: Colors.white,
        ),
        popupMenuTheme: const PopupMenuThemeData(
          color: Colors.white,
          shape: RoundedRectangleBorder(),
        ),
        dialogTheme: const DialogTheme(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(),
        ),
        cardColor: Colors.white,
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: Colors.black,
          ),
        ),
        listTileTheme: ListTileThemeData(
          dense: true,
          selectedTileColor: Colors.grey.shade300,
          selectedColor: Colors.black,
          horizontalTitleGap: 0,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              color: Colors.black54,
            ),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.red),
          ),
        ),
        scrollbarTheme: ScrollbarThemeData(
          thickness: MaterialStateProperty.all(3),
          thumbVisibility: MaterialStateProperty.all(true),
        ),
        sliderTheme: const SliderThemeData(
          thumbColor: Colors.red,
          activeTrackColor: Colors.red,
          inactiveTrackColor: Colors.grey,
          trackShape: RectangularSliderTrackShape(),
          trackHeight: 2,
          thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
        ),
        colorScheme: ColorScheme.fromSwatch()
            .copyWith(
              primary: Colors.red,
              secondary: Colors.red,
              brightness: Brightness.light,
            )
            .copyWith(background: Colors.white),
      );

  ThemeData _buildDarkTheme(TextTheme textTheme) => ThemeData(
        scaffoldBackgroundColor: Colors.black,
        textTheme: textTheme,
        switchTheme: SwitchThemeData(
          thumbColor: MaterialStateColor.resolveWith((states) {
            return states.contains(MaterialState.selected)
                ? Colors.red
                : Colors.grey;
          }),
          trackColor: MaterialStateColor.resolveWith((states) {
            return states.contains(MaterialState.selected)
                ? Colors.red.withOpacity(0.5)
                : Colors.grey;
          }),
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: false,
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: textTheme.labelSmall,
          unselectedLabelStyle: textTheme.labelSmall,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          backgroundColor: Colors.black,
        ),
        popupMenuTheme: const PopupMenuThemeData(
          color: Color.fromARGB(255, 30, 30, 30),
          shape: RoundedRectangleBorder(),
        ),
        dialogTheme: const DialogTheme(
          backgroundColor: Color.fromARGB(255, 30, 30, 30),
          shape: RoundedRectangleBorder(),
        ),
        cardColor: const Color.fromARGB(255, 30, 30, 30),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
          ),
        ),
        listTileTheme: ListTileThemeData(
          dense: true,
          selectedTileColor: Colors.grey.shade600,
          selectedColor: Colors.white,
          horizontalTitleGap: 0,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              color: Colors.white70,
            ),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.red),
          ),
        ),
        scrollbarTheme: ScrollbarThemeData(
          thumbVisibility: MaterialStateProperty.all(true),
        ),
        sliderTheme: const SliderThemeData(
          thumbColor: Colors.red,
          activeTrackColor: Colors.red,
          inactiveTrackColor: Colors.grey,
          trackShape: RectangularSliderTrackShape(),
          trackHeight: 2,
          thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
        ),
        colorScheme: ColorScheme.fromSwatch()
            .copyWith(
              primary: Colors.red,
              secondary: Colors.red,
              brightness: Brightness.dark,
            )
            .copyWith(background: Colors.black),
      );

  ThemeData _buildWinterTheme(TextTheme textTheme) => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A1628),
        unselectedWidgetColor: const Color(0xFFB8CDE3),
        textTheme: textTheme,
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: false,
          backgroundColor: Color(0xFF0D1E36),
          foregroundColor: Color(0xFFEAF4FF),
        ),
        switchTheme: SwitchThemeData(
          thumbColor: MaterialStateColor.resolveWith((states) {
            return states.contains(MaterialState.selected)
                ? const Color(0xFF69C0FF)
                : const Color(0xFF8FA6BD);
          }),
          trackColor: MaterialStateColor.resolveWith((states) {
            return states.contains(MaterialState.selected)
                ? const Color(0xFF69C0FF).withOpacity(0.45)
                : const Color(0xFF3B5068);
          }),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: textTheme.labelSmall,
          unselectedLabelStyle: textTheme.labelSmall,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          backgroundColor: const Color(0xFF0D1E36),
          selectedItemColor: const Color(0xFF8FD3FF),
          unselectedItemColor: const Color(0xFF8FA6BD),
        ),
        popupMenuTheme: const PopupMenuThemeData(
          color: Color(0xFF12263F),
          shape: RoundedRectangleBorder(),
        ),
        dialogTheme: const DialogTheme(
          backgroundColor: Color(0xFF12263F),
          shape: RoundedRectangleBorder(),
        ),
        cardColor: const Color(0xFF12263F),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF8FD3FF),
          ),
        ),
        listTileTheme: const ListTileThemeData(
          dense: true,
          selectedTileColor: Color(0xFF1C3A5E),
          selectedColor: Color(0xFFEAF4FF),
          horizontalTitleGap: 0,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              color: Color(0xFF6B86A3),
            ),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF69C0FF)),
          ),
        ),
        scrollbarTheme: ScrollbarThemeData(
          thumbVisibility: MaterialStateProperty.all(true),
        ),
        sliderTheme: const SliderThemeData(
          thumbColor: Color(0xFF69C0FF),
          activeTrackColor: Color(0xFF69C0FF),
          inactiveTrackColor: Color(0xFF3B5068),
          trackShape: RectangularSliderTrackShape(),
          trackHeight: 2,
          thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
        ),
        colorScheme: ColorScheme.fromSwatch()
            .copyWith(
              primary: const Color(0xFF69C0FF),
              secondary: const Color(0xFF8FD3FF),
              brightness: Brightness.dark,
            )
            .copyWith(background: const Color(0xFF0A1628)),
      );

}
