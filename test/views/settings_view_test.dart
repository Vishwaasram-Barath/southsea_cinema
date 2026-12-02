import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/views/settings_view.dart';

Future<void> _ignoreThemeChange(bool _) async {}

ThemeData _darkTheme() {
  return ThemeData.dark().copyWith(
    colorScheme: ColorScheme.fromSeed(
      seedColor: cinemaBrand,
      primary: cinemaBrand,
      surface: cinemaSurface,
    ).copyWith(onSurface: cinemaFontWhite),
  );
}

ThemeData _lightTheme() {
  return ThemeData.light().copyWith(
    colorScheme: ColorScheme.fromSeed(
      seedColor: cinemaBrand,
      brightness: Brightness.light,
      primary: cinemaBrand,
      surface: Colors.white,
    ).copyWith(onSurface: cinemaSurface),
  );
}

Future<void> _expectSettingsTextUsesTheme(
  WidgetTester tester, {
  required ThemeData theme,
  required Color onSurface,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: SettingsView(onDarkModeChanged: _ignoreThemeChange),
    ),
  );
  await tester.pumpAndSettle();

  expect(
    tester.widget<Text>(find.text('Customer Profile')).style?.color,
    onSurface,
  );
  expect(
    tester
        .widget<Text>(find.text('Receive newsletter and offers'))
        .style
        ?.color,
    onSurface,
  );

  await tester.enterText(find.widgetWithText(TextField, 'Full name'), 'Alex');
  await tester.tap(find.text('Save Settings'));
  await tester.pumpAndSettle();

  expect(
    tester.widget<Text>(find.text('Settings saved for Alex')).style?.color,
    onSurface,
  );
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('Settings text uses the existing dark theme colors',
      (WidgetTester tester) async {
    await _expectSettingsTextUsesTheme(
      tester,
      theme: _darkTheme(),
      onSurface: cinemaFontWhite,
    );
  });

  testWidgets('Settings text uses the active light theme colors',
      (WidgetTester tester) async {
    await _expectSettingsTextUsesTheme(
      tester,
      theme: _lightTheme(),
      onSurface: cinemaSurface,
    );
  });

  testWidgets('SettingsView shows the saved theme mode',
      (WidgetTester tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(<String, Object>{
      prefDarkMode: false,
    });

    await tester.pumpWidget(
      MaterialApp(
        home: SettingsView(onDarkModeChanged: _ignoreThemeChange),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Light mode'), findsOneWidget);
    expect(
      tester.widget<Switch>(find.byKey(const Key('dark_mode_switch'))).value,
      isFalse,
    );
  });

  testWidgets('Changing the theme switch calls the callback',
      (WidgetTester tester) async {
    bool? selectedDarkMode;
    Future<void> onDarkModeChanged(bool isDarkMode) async {
      selectedDarkMode = isDarkMode;
    }

    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(<String, Object>{
      prefDarkMode: true,
    });

    await tester.pumpWidget(
      MaterialApp(
        home: SettingsView(onDarkModeChanged: onDarkModeChanged),
      ),
    );
    await tester.pumpAndSettle();

    final Finder darkModeSwitch = find.byKey(const Key('dark_mode_switch'));
    await tester.ensureVisible(darkModeSwitch);
    await tester.tap(darkModeSwitch);
    await tester.pumpAndSettle();

    expect(selectedDarkMode, isFalse);
    expect(find.text('Light mode'), findsOneWidget);
  });

  testWidgets('SettingsView displays the form fields, switch and save button',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SettingsView(onDarkModeChanged: _ignoreThemeChange),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Customer Profile'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(3));
    expect(find.byType(Switch), findsNWidgets(2));
    expect(find.text('Save Settings'), findsOneWidget);
  });

  testWidgets('SettingsView pre-fills saved settings on open',
      (WidgetTester tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(<String, Object>{
      prefName: 'Sam Taylor',
      prefAddress: '5 Beach Road, Southsea',
      prefEmail: 'sam.taylor@example.com',
      prefNewsletter: true,
    });

    await tester.pumpWidget(
      MaterialApp(
        home: SettingsView(onDarkModeChanged: _ignoreThemeChange),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sam Taylor'), findsOneWidget);
    expect(find.text('5 Beach Road, Southsea'), findsOneWidget);
    expect(find.text('sam.taylor@example.com'), findsOneWidget);
    final Switch switchWidget =
        tester.widget<Switch>(find.byType(Switch).first);
    expect(switchWidget.value, isTrue);
  });

  testWidgets('Saving settings stores them and they load again on reopen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SettingsView(onDarkModeChanged: _ignoreThemeChange),
      ),
    );
    await tester.pumpAndSettle();

    final Finder nameField = find.widgetWithText(TextField, 'Full name');
    final Finder addressField = find.widgetWithText(TextField, 'Address');
    final Finder emailField = find.widgetWithText(TextField, 'Email address');

    await tester.enterText(nameField, 'Alex Smith');
    await tester.enterText(addressField, '10 Elm Road, Portsmouth');
    await tester.enterText(emailField, 'alex@example.com');

    final Finder switchFinder = find.byType(Switch).first;
    expect(tester.widget<Switch>(switchFinder).value, isFalse);
    await tester.tap(switchFinder);
    await tester.pump();
    expect(tester.widget<Switch>(switchFinder).value, isTrue);

    await tester.tap(find.text('Save Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Settings saved for Alex Smith'), findsOneWidget);

    final SharedPreferencesAsync prefs = SharedPreferencesAsync();
    expect(await prefs.getString(prefName), 'Alex Smith');
    expect(await prefs.getString(prefAddress), '10 Elm Road, Portsmouth');
    expect(await prefs.getString(prefEmail), 'alex@example.com');
    expect(await prefs.getBool(prefNewsletter), isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      MaterialApp(
        home: SettingsView(onDarkModeChanged: _ignoreThemeChange),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alex Smith'), findsOneWidget);
    expect(find.text('10 Elm Road, Portsmouth'), findsOneWidget);
    expect(find.text('alex@example.com'), findsOneWidget);
    final Switch reopenedSwitch =
        tester.widget<Switch>(find.byType(Switch).first);
    expect(reopenedSwitch.value, isTrue);
  });
}
