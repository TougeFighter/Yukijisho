import 'package:hive_flutter/hive_flutter.dart';

/// Holds persisted app settings that are not tied to media, Anki, or the
/// database.
class AppSettings {
  /// Creates a settings store backed by [preferences].
  AppSettings({
    required this.preferences,
    required this.isChineseLanguage,
    required this.onChanged,
  });

  /// Persistent key-value store for app settings.
  final Box preferences;

  /// Whether the active target language is Chinese.
  final bool Function() isChineseLanguage;

  /// Called after a setting that affects widgets changes.
  final void Function() onChanged;

  /// Maximum number of headwords in a returned dictionary result for
  /// performance purposes.
  final int defaultMaximumDictionaryTermsInResult = 10;

  /// Search debounce delay in milliseconds by default.
  final int defaultSearchDebounceDelay = 100;

  /// Default Chinese text size.
  final double defaultChineseTextSize = 18;

  /// Default dictionary font size for meanings.
  final double defaultDictionaryFontSize = 16;

  /// Whether or not searching in the app is performed without hitting the
  /// submit button.
  bool get autoSearchEnabled {
    return preferences.get('auto_search', defaultValue: true);
  }

  /// Toggle auto search option.
  void toggleAutoSearchEnabled() async {
    await preferences.put('auto_search', !autoSearchEnabled);
  }

  /// The search debounce delay in milliseconds for searching in the app..
  int get searchDebounceDelay {
    return preferences.get('auto_search_debounce_delay',
        defaultValue: defaultSearchDebounceDelay);
  }

  /// Sets the debounce delay in milliseconds for searching in the app..
  void setSearchDebounceDelay(int debounceDelay) async {
    await preferences.put('auto_search_debounce_delay', debounceDelay);
  }

  /// The search debounce delay in milliseconds for searching in the app..
  double get dictionaryFontSize {
    if (isChineseLanguage()) {
      return chineseTextSize;
    }
    return preferences.get('dictionary_entry_font_size',
        defaultValue: defaultDictionaryFontSize);
  }

  /// Sets the debounce delay in milliseconds for searching in the app..
  void setDictionaryFontSize(double fontSize) async {
    if (isChineseLanguage()) {
      await setChineseTextSize(fontSize);
      return;
    }
    await preferences.put('dictionary_entry_font_size', fontSize);
  }

  /// The selected Chinese script mode: auto, simplified, or traditional.
  String get chineseScript {
    return preferences.get('chinese_script', defaultValue: 'auto');
  }

  /// Persist the Chinese script mode.
  Future<void> setChineseScript(String script) async {
    await preferences.put('chinese_script', script);
    onChanged();
  }

  /// The selected Chinese font setting: auto, NotoSansSC, NotoSansTC, or
  /// system.
  String get chineseFontFamilySetting {
    return preferences.get('chinese_font_family', defaultValue: 'auto');
  }

  /// Persist the Chinese font setting.
  Future<void> setChineseFontFamily(String fontFamily) async {
    await preferences.put('chinese_font_family', fontFamily);
    onChanged();
  }

  /// The target Chinese text size.
  double get chineseTextSize {
    final double value = (preferences
            .get('chinese_text_size', defaultValue: defaultChineseTextSize) as num)
        .toDouble();
    return value.clamp(12, 32).toDouble();
  }

  /// Persist the target Chinese text size.
  Future<void> setChineseTextSize(double size) async {
    await preferences.put('chinese_text_size', size.clamp(12, 32).toDouble());
    onChanged();
  }

  /// The search debounce delay in milliseconds for searching in the app..
  bool get closeCreatorOnExport {
    return preferences.get('close_on_export', defaultValue: false);
  }

  /// Sets the debounce delay in milliseconds for searching in the app..
  void toggleCloseCreatorOnExport() async {
    await preferences.put('close_on_export', !closeCreatorOnExport);
  }

  /// Whether or not it is the app's first time setup to show the languages
  /// dialog.
  bool get isFirstTimeSetup {
    return preferences.get('first_time_setup', defaultValue: true);
  }

  /// Sets the first time setup flag so the first time message does not show
  /// again.
  void setFirstTimeSetupFlag() async {
    await preferences.put('first_time_setup', false);
  }

  /// The maximum dictionary terms in a result.
  int get maximumTerms {
    return preferences.get('maximum_terms',
        defaultValue: defaultMaximumDictionaryTermsInResult);
  }

  /// Sets the maximum dictionary terms in a result.
  void setMaximumTerms(int value) async {
    await preferences.put('maximum_terms', value);
  }

  /// The current home tab index. The order of the tab indexes is based on
  /// the ordering of media types.
  int get currentHomeTabIndex =>
      preferences.get('current_home_tab_index', defaultValue: 0);

  /// Persist the new tab after switching home tabs.
  Future<void> setCurrentHomeTabIndex(int index) async {
    await preferences.put('current_home_tab_index', index);
  }

  /// Get the saved value that the user has set for the tags field.
  String get savedTags {
    return preferences.get('saved_tags', defaultValue: '');
  }

  /// Set the saved value that the user has set for the tags field.
  void setSavedTags(String value) async {
    await preferences.put('saved_tags', value);
  }

  /// Get whether or not bookmarks have been populated.
  bool get populateBookmarksFlag {
    return preferences.get('populate_bookmarks', defaultValue: false);
  }

  /// Sets the populate bookmarks flag so bookmarks don't get added again.
  void setPopulateBookmarksFlag() async {
    await preferences.put('populate_bookmarks', true);
  }
}
