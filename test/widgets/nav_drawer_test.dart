import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';

ThemeData _darkTheme() {
  return ThemeData.dark().copyWith(
    scaffoldBackgroundColor: cinemaBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: cinemaBrand,
      primary: cinemaBrand,
      surface: cinemaSurface,
    ).copyWith(
      onSurface: cinemaFontWhite,
      onSurfaceVariant: cinemaFontMuted,
    ),
  );
}

ThemeData _lightTheme() {
  return ThemeData.light().copyWith(
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(
      seedColor: cinemaBrand,
      brightness: Brightness.light,
      primary: cinemaBrand,
      surface: Colors.white,
    ).copyWith(
      onSurface: cinemaSurface,
      onSurfaceVariant: const Color(0xFF5F6675),
    ),
  );
}

Future<void> _expectDrawerColors(
  WidgetTester tester, {
  required ThemeData theme,
  required Color backgroundColor,
  required Color surfaceColor,
  required Color textColor,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: const Scaffold(body: NavDrawer()),
    ),
  );

  expect(
    tester.widget<Drawer>(find.byType(Drawer)).backgroundColor,
    backgroundColor,
  );

  final Finder headerFinder = find
      .ancestor(of: find.text(appTitle), matching: find.byType(Container))
      .first;
  expect(
    tester.widget<Container>(headerFinder).color,
    surfaceColor,
  );
  expect(
    tester.widget<Text>(find.text(appTitle)).style?.color,
    textColor,
  );
  expect(
    tester.widget<Text>(find.text('My Basket')).style?.color,
    textColor,
  );
  expect(
    tester.widget<Icon>(find.byIcon(Icons.close)).color,
    cinemaBrand,
  );
}

void main() {
  testWidgets('NavDrawer preserves the existing dark theme colors',
      (WidgetTester tester) async {
    await _expectDrawerColors(
      tester,
      theme: _darkTheme(),
      backgroundColor: cinemaBackground,
      surfaceColor: cinemaSurface,
      textColor: cinemaFontWhite,
    );
  });

  testWidgets('NavDrawer uses the active light theme colors',
      (WidgetTester tester) async {
    await _expectDrawerColors(
      tester,
      theme: _lightTheme(),
      backgroundColor: Colors.white,
      surfaceColor: Colors.white,
      textColor: cinemaSurface,
    );
  });
}
