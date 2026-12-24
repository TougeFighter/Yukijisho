import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:yuuna/language.dart';
import 'package:yuuna/models.dart';

/// Helpers for selecting bundled Chinese fonts in the app, subtitles, and
/// embedded readers.
class ChineseFonts {
  /// Mapping of accepted local font names to their bundled family names.
  static const Map<String, String> localFontFamilies = {
    'notosanssc': 'NotoSansSC',
    'noto sans sc': 'NotoSansSC',
    'notosanstc': 'NotoSansTC',
    'noto sans tc': 'NotoSansTC',
  };

  /// Returns the bundled family for [name], or null when [name] is not a
  /// bundled family or refers to the system font.
  static String? localFamilyForName(String name) {
    String key = name.trim().toLowerCase();
    if (key.isEmpty || key == 'system') {
      return null;
    }
    return localFontFamilies[key];
  }

  /// Whether [name] is a valid subtitle font name.
  static bool isValidSubtitleFontName(String name) {
    String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return true;
    }

    String key = trimmed.toLowerCase();
    if (key == 'system' || localFontFamilies.containsKey(key)) {
      return true;
    }

    try {
      GoogleFonts.getFont(trimmed);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// The effective Chinese font family for the current settings. Returns null
  /// when the system font is requested or the target language is not Chinese.
  static String? effectiveChineseFontFamily(AppModel appModel) {
    if (appModel.targetLanguage is! ChineseLanguage) {
      return null;
    }

    String setting = appModel.chineseFontFamilySetting;
    if (setting == 'system') {
      return null;
    }
    if (setting == 'NotoSansSC' || setting == 'NotoSansTC') {
      return setting;
    }
    return appModel.chineseScript == 'traditional'
        ? 'NotoSansTC'
        : 'NotoSansSC';
  }

  /// Builds a subtitle style using a bundled font when applicable, falling
  /// back to Google Fonts for arbitrary font names.
  static TextStyle subtitleStyle({
    required AppModel appModel,
    required String fontName,
    double? fontSize,
    Color? color,
    Paint? foreground,
  }) {
    String trimmed = fontName.trim();
    String? chineseFamily = effectiveChineseFontFamily(appModel);

    if (trimmed.isEmpty) {
      return TextStyle(
        fontFamily: chineseFamily,
        fontSize: fontSize,
        color: color,
        foreground: foreground,
      );
    }

    String key = trimmed.toLowerCase();
    String? localFamily = localFamilyForName(trimmed);
    if (localFamily != null) {
      return TextStyle(
        fontFamily: localFamily,
        fontSize: fontSize,
        color: color,
        foreground: foreground,
      );
    }
    if (key == 'system') {
      return TextStyle(
        fontFamily: chineseFamily,
        fontSize: fontSize,
        color: color,
        foreground: foreground,
      );
    }

    try {
      return GoogleFonts.getFont(
        trimmed,
        fontSize: fontSize,
        color: color,
        foreground: foreground,
      );
    } catch (_) {
      return TextStyle(
        fontFamily: chineseFamily,
        fontSize: fontSize,
        color: color,
        foreground: foreground,
      );
    }
  }
}
