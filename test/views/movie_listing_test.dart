import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/views/movie_listing.dart';

const Movie _movie = Movie(
  id: 'test',
  title: 'Test Movie',
  ageRating: 'PG',
  synopsis: 'A test synopsis.',
  screeningTime: 'Friday 18:00',
  imagePath: '',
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
  );
}

Future<void> _expectDropdownColors(
  WidgetTester tester, {
  required ThemeData theme,
  required Color backgroundColor,
  required Color textColor,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: const MovieListing(movie: _movie),
    ),
  );

  await tester.tap(find.byType(DropdownMenu<int>));
  await tester.pumpAndSettle();

  final DropdownMenu<int> dropdown =
      tester.widget<DropdownMenu<int>>(find.byType(DropdownMenu<int>));
  final Finder numberFinder = find.text('1').last;
  final Text number = tester.widget<Text>(numberFinder);
  final Color? numberColor = number.style?.color ??
      DefaultTextStyle.of(tester.element(numberFinder)).style.color;
  expect(numberColor, textColor);
  expect(
    dropdown.menuStyle?.backgroundColor?.resolve(const <WidgetState>{}),
    backgroundColor,
  );
}

Future<void> _expectListingColors(
  WidgetTester tester, {
  required ThemeData theme,
  required Color backgroundColor,
  required Color textColor,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: const MovieListing(movie: _movie),
    ),
  );

  final Finder detailsFinder = find
      .ancestor(
        of: find.text('${_movie.title} (${_movie.ageRating})'),
        matching: find.byType(Container),
      )
      .first;
  final Container details = tester.widget<Container>(detailsFinder);
  expect((details.decoration! as BoxDecoration).color, backgroundColor);

  final List<String> themedText = <String>[
    '${_movie.title} (${_movie.ageRating})',
    _movie.synopsis,
    'Southsea Cinema Room',
    _movie.screeningTime,
    'Please note that Discounts / Membership Benefits will be applied once you have selected your tickets',
    'Select Quantities (Up to 5 in total)',
    'Tickets',
    _movie.formattedPrice,
  ];

  for (final String text in themedText) {
    expect(tester.widget<Text>(find.text(text)).style?.color, textColor);
  }

  await tester.tap(find.text('ADD TO ORDER'));
  await tester.pump();
  expect(
    tester.widget<Text>(find.text('Choose at least one ticket.')).style?.color,
    textColor,
  );
}

void main() {
  testWidgets('Ticket dropdown uses readable dark-theme colors',
      (WidgetTester tester) async {
    await _expectDropdownColors(
      tester,
      theme: _darkTheme(),
      backgroundColor: cinemaSurface,
      textColor: cinemaFontWhite,
    );
  });

  testWidgets('Ticket dropdown uses readable light-theme colors',
      (WidgetTester tester) async {
    await _expectDropdownColors(
      tester,
      theme: _lightTheme(),
      backgroundColor: Colors.white,
      textColor: cinemaSurface,
    );
  });

  testWidgets('Film page uses the existing dark theme colors',
      (WidgetTester tester) async {
    await _expectListingColors(
      tester,
      theme: _darkTheme(),
      backgroundColor: cinemaSurface,
      textColor: cinemaFontWhite,
    );
  });

  testWidgets('Film page uses the active light theme colors',
      (WidgetTester tester) async {
    await _expectListingColors(
      tester,
      theme: _lightTheme(),
      backgroundColor: Colors.white,
      textColor: cinemaSurface,
    );
  });
}
