import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:yuuna/src/models/app_theme.dart';

class _ThemeNotifier extends ChangeNotifier {
  void update() => notifyListeners();
}

void main() {
  testWidgets('theme switches live without restarting the app',
      (tester) async {
    late Directory tempDir;
    late Box box;
    await tester.runAsync(() async {
      tempDir = await Directory.systemTemp.createTemp('yuuna_theme_test');
      Hive.init(tempDir.path);
      box = await Hive.openBox('appModel');
    });
    addTearDown(() async {
      await tester.runAsync(() async {
        await box.close();
        await Hive.close();
        await tempDir.delete(recursive: true);
      });
    });

    final notifier = _ThemeNotifier();
    final appTheme = AppTheme(
      preferences: box,
      textTheme: () => ThemeData.light().textTheme,
      onChanged: notifier.update,
    );

    late BuildContext captured;
    await tester.pumpWidget(
      AnimatedBuilder(
        animation: notifier,
        builder: (context, _) {
          return MaterialApp(
            theme: appTheme.lightTheme,
            darkTheme: appTheme.darkTheme,
            themeMode: appTheme.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: Builder(
              builder: (context) {
                captured = context;
                return const SizedBox.shrink();
              },
            ),
          );
        },
      ),
    );
    expect(Theme.of(captured).scaffoldBackgroundColor, Colors.white);
    expect(appTheme.themeKey, AppTheme.themeLight);

    await tester.runAsync(() => appTheme.setTheme(AppTheme.themeWinter));
    await tester.pumpAndSettle();
    expect(box.get('app_theme'), AppTheme.themeWinter);
    expect(box.get('is_dark_mode'), isTrue);
    expect(
      Theme.of(captured).scaffoldBackgroundColor,
      const Color(0xFF0A1628),
    );

    await tester.runAsync(() => appTheme.setTheme(AppTheme.themeLight));
    await tester.pumpAndSettle();
    expect(box.get('app_theme'), AppTheme.themeLight);
    expect(box.get('is_dark_mode'), isFalse);
    expect(Theme.of(captured).scaffoldBackgroundColor, Colors.white);
  });
}
