import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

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

void main() {
  group('PrimaryButton', () {
    testWidgets('renders its label', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: PrimaryButton(label: 'Book', onPressed: () {})),
        ),
      );
      expect(find.text('Book'), findsOneWidget);
    });

    testWidgets('invokes onPressed when tapped', (WidgetTester tester) async {
      bool wasPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
              body: PrimaryButton(
                  label: 'Book',
                  onPressed: () {
                    wasPressed = true;
                  })),
        ),
      );

      await tester.tap(find.text('Book'));
      await tester.pump();

      expect(wasPressed, isTrue);
    });

    testWidgets('uses the active dark theme colors',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: _darkTheme(),
          home: Scaffold(
            body: PrimaryButton(label: 'Book', onPressed: () {}),
          ),
        ),
      );

      final ButtonStyle style =
          tester.widget<ElevatedButton>(find.byType(ElevatedButton)).style!;
      expect(
        style.backgroundColor!.resolve(const <WidgetState>{}),
        cinemaBrand,
      );
      expect(
        style.foregroundColor!.resolve(const <WidgetState>{}),
        cinemaFontWhite,
      );
    });

    testWidgets('uses the active light theme colors',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: _lightTheme(),
          home: Scaffold(
            body: PrimaryButton(label: 'Book', onPressed: () {}),
          ),
        ),
      );

      final ButtonStyle style =
          tester.widget<ElevatedButton>(find.byType(ElevatedButton)).style!;
      expect(
        style.backgroundColor!.resolve(const <WidgetState>{}),
        cinemaBrand,
      );
      expect(
        style.foregroundColor!.resolve(const <WidgetState>{}),
        cinemaSurface,
      );
    });
  });
}
