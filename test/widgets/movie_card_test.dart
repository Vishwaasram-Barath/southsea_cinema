import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/widgets/movie_card.dart';

const Movie _movie = Movie(
  id: 'test',
  title: 'Test Movie',
  ageRating: 'PG',
  synopsis: 'A test synopsis.',
  screeningTime: 'Friday 18:00',
  imagePath: 'assets/images/Dune2.jpeg',
  price: 10,
);

ThemeData _darkTheme() {
  return ThemeData.dark().copyWith(
    colorScheme: ColorScheme.fromSeed(
      seedColor: cinemaBrand,
      primary: cinemaBrand,
      surface: cinemaSurface,
    ).copyWith(
      onSurface: cinemaFontWhite,
      onSurfaceVariant: cinemaFontMuted,
    ),
    appBarTheme: const AppBarTheme(titleTextStyle: cinemaHeaderStyle),
  );
}

ThemeData _lightTheme() {
  return ThemeData.light().copyWith(
    colorScheme: ColorScheme.fromSeed(
      seedColor: cinemaBrand,
      brightness: Brightness.light,
      primary: cinemaBrand,
      surface: Colors.white,
    ).copyWith(
      onSurface: cinemaSurface,
      onSurfaceVariant: const Color(0xFF5F6675),
    ),
    appBarTheme: AppBarTheme(
      titleTextStyle: cinemaHeaderStyle.copyWith(color: cinemaSurface),
    ),
  );
}

void main() {
  testWidgets('MovieCard keeps the existing colors in the dark theme',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _darkTheme(),
        home: const Scaffold(body: MovieCard(movie: _movie)),
      ),
    );

    expect(tester.widget<Card>(find.byType(Card)).color, cinemaSurface);
    expect(
      tester.widget<Text>(find.text('Test Movie')).style?.color,
      cinemaFontWhite,
    );
    expect(
      tester.widget<Text>(find.text('PG')).style?.color,
      cinemaFontMuted,
    );
    expect(
      tester.widget<Text>(find.text('A test synopsis.')).style?.color,
      cinemaFontWhite,
    );
    expect(
      tester.widget<Text>(find.text('Friday 18:00')).style?.color,
      cinemaFontWhite,
    );
  });

  testWidgets('MovieCard uses the active light theme colors',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _lightTheme(),
        home: const Scaffold(body: MovieCard(movie: _movie)),
      ),
    );

    expect(tester.widget<Card>(find.byType(Card)).color, Colors.white);
    expect(
      tester.widget<Text>(find.text('Test Movie')).style?.color,
      cinemaSurface,
    );
    expect(
      tester.widget<Text>(find.text('PG')).style?.color,
      const Color(0xFF5F6675),
    );
    expect(
      tester.widget<Text>(find.text('A test synopsis.')).style?.color,
      cinemaSurface,
    );
    expect(
      tester.widget<Text>(find.text('Friday 18:00')).style?.color,
      cinemaSurface,
    );
  });
}
