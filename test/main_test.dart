import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/main.dart';
import 'package:southsea_cinema/views/movie_listing.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:southsea_cinema/views/settings_view.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:flutter/foundation.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';

Future<void> bookTickets(WidgetTester tester, String quantity) async {
  await tester.tap(find.text('Book').first);
  await tester.pumpAndSettle();

  await tester.tap(find.byType(DropdownMenu<int>));
  await tester.pumpAndSettle();
  await tester.tap(find.text(quantity).last);
  await tester.pumpAndSettle();

  await tester.tap(find.text('ADD TO ORDER'));
  await tester.pump();
}

Future<void> openBasket(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.menu));
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    await tester.tap(find.text('My Basket'));
    await tester.pumpAndSettle();
  });
  await tester.pumpAndSettle();
}

Future<void> tapCheckout(WidgetTester tester) async {
  await tester.runAsync(() async {
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();
  });
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    rootBundle.clear();
    BasketRepository.instance.clear();
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    sqfliteFfiInit();
    final Database database = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: CinemaDatabase.instance.createTables,
      ),
    );
    CinemaDatabase.instance.setDatabase(database);
  });

  tearDown(() async {
    await CinemaDatabase.instance.close();
  });

  testWidgets(
      'App defines both themes and continues to use the original dark theme',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SouthseaCinemaApp());

    final MaterialApp app =
        tester.widget<MaterialApp>(find.byType(MaterialApp));
    final ThemeData expectedDarkTheme = ThemeData.dark().copyWith(
      scaffoldBackgroundColor: cinemaBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: cinemaBrand,
        primary: cinemaBrand,
        surface: cinemaSurface,
      ).copyWith(
        onSurface: cinemaFontWhite,
        onSurfaceVariant: cinemaFontMuted,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: cinemaSurface,
        iconTheme: IconThemeData(color: cinemaBrand),
        titleTextStyle: cinemaHeaderStyle,
        elevation: 0,
      ),
    );

    expect(app.theme?.brightness, Brightness.light);
    expect(app.theme?.colorScheme.brightness, Brightness.light);
    expect(app.theme?.colorScheme.onSurface, cinemaSurface);
    expect(app.theme?.colorScheme.onSurfaceVariant, const Color(0xFF5F6675));
    expect(app.darkTheme?.colorScheme.onSurface, cinemaFontWhite);
    expect(app.darkTheme?.scaffoldBackgroundColor,
        expectedDarkTheme.scaffoldBackgroundColor);
    expect(app.darkTheme?.colorScheme, expectedDarkTheme.colorScheme);
    expect(app.darkTheme?.appBarTheme, expectedDarkTheme.appBarTheme);
    expect(app.themeMode, ThemeMode.dark);

    final ThemeData activeTheme = Theme.of(tester.element(find.text(appTitle)));
    expect(activeTheme.scaffoldBackgroundColor, cinemaBackground);
    expect(activeTheme.colorScheme, expectedDarkTheme.colorScheme);
    expect(activeTheme.appBarTheme, expectedDarkTheme.appBarTheme);
  });

  testWidgets('App defaults to dark when no theme preference is saved',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SouthseaCinemaApp());
    await tester.pumpAndSettle();

    final MaterialApp app =
        tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.text(appTitle))).scaffoldBackgroundColor,
      cinemaBackground,
    );
  });

  testWidgets('App restores the saved dark theme preference',
      (WidgetTester tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(<String, Object>{
      prefDarkMode: true,
    });

    await tester.pumpWidget(const SouthseaCinemaApp());
    await tester.pumpAndSettle();

    final MaterialApp app =
        tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.text(appTitle))).scaffoldBackgroundColor,
      cinemaBackground,
    );
  });

  testWidgets('App restores the saved light theme preference',
      (WidgetTester tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(<String, Object>{
      prefDarkMode: false,
    });

    await tester.pumpWidget(const SouthseaCinemaApp());
    await tester.pumpAndSettle();

    final MaterialApp app =
        tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);
    expect(
      Theme.of(tester.element(find.text(appTitle))).scaffoldBackgroundColor,
      Colors.white,
    );
  });

  testWidgets('Settings route callback updates and saves the theme',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SouthseaCinemaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Settings'));
    await tester.pumpAndSettle();

    final SettingsView settingsView =
        tester.widget<SettingsView>(find.byType(SettingsView));
    await settingsView.onDarkModeChanged(false);
    await tester.pumpAndSettle();

    MaterialApp app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);

    final SharedPreferencesAsync prefs = SharedPreferencesAsync();
    expect(await prefs.getBool(prefDarkMode), isFalse);

    await settingsView.onDarkModeChanged(true);
    await tester.pumpAndSettle();

    app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(await prefs.getBool(prefDarkMode), isTrue);
  });

  testWidgets('Home page displays movies and booking buttons',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SouthseaCinemaApp());
    await tester.pumpAndSettle();

    expect(find.text(appTitle), findsOneWidget);

    expect(find.text('Dune Part II'), findsOneWidget);
    expect(find.text('Interstellar'), findsOneWidget);

    expect(find.text('Book'), findsNWidgets(2));
  });

  testWidgets('Book button opens the selected movie listing',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SouthseaCinemaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Book').first);
    await tester.pumpAndSettle();

    expect(find.byType(MovieListing), findsOneWidget);
    expect(find.text('Dune Part II (PG)'), findsOneWidget);
    expect(
        find.text(
            'Paul Atreides unites with Chani and the Fremen while seeking revenge against the conspirators who destroyed his family.'),
        findsOneWidget);
    expect(find.text('Friday 9 OCT 18:00'), findsOneWidget);

    await tester.tap(find.byType(DropdownMenu<int>));
    await tester.pumpAndSettle();

    await tester.tap(find.text('1').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('ADD TO ORDER'));
    await tester.pump();

    expect(find.text('1 ticket(s) added to your order'), findsOneWidget);
  });

  testWidgets('Drawer My Basket opens the basket page',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SouthseaCinemaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      await tester.tap(find.text('My Basket'));
      await tester.pumpAndSettle();
    });
    await tester.pumpAndSettle();

    expect(find.byType(BasketView), findsOneWidget);
  });

  testWidgets('Drawer My Settings opens the settings page',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SouthseaCinemaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    await tester.tap(find.text('My Settings'));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsView), findsOneWidget);
  });
  test('Android is supported', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(isSupportedPlatform(), isTrue);
    debugDefaultTargetPlatformOverride = null;
  });

  test('Other platforms are not supported', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(isSupportedPlatform(), isFalse);
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    expect(isSupportedPlatform(), isFalse);
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    expect(isSupportedPlatform(), isFalse);
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    expect(isSupportedPlatform(), isFalse);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('The unsupported platform screen explains what to do',
      (WidgetTester tester) async {
    await tester.pumpWidget(const UnsupportedPlatformApp());
    expect(find.textContaining('Android emulator'), findsOneWidget);
  });
  testWidgets('Tickets for a JSON film can be added and removed',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SouthseaCinemaApp());
    await tester.pumpAndSettle();

    await bookTickets(tester, '2');
    await openBasket(tester);

    expect(find.text('2 x Dune Part II'), findsOneWidget);
    expect(find.text('£15.00'), findsWidgets);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump();

    expect(find.text('Your basket is empty'), findsOneWidget);
    expect(BasketRepository.instance.getItems(), isEmpty);
  });

  testWidgets('Checkout saves a booking and clears the basket',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SouthseaCinemaApp());
    await tester.pumpAndSettle();

    await bookTickets(tester, '1');
    await openBasket(tester);

    expect(find.text('1 x Dune Part II'), findsOneWidget);

    await tapCheckout(tester);

    expect(
      find.textContaining('Thanks, your tickets are booked'),
      findsOneWidget,
    );
    expect(find.text('Your basket is empty'), findsOneWidget);
    expect(BasketRepository.instance.getItems(), isEmpty);

    final List<Booking>? bookings = await tester.runAsync(() async {
      return await CinemaDatabase.instance.getAllBookings();
    });

    expect(bookings, isNotNull);
    if (bookings != null) {
      expect(bookings.length, 1);
      expect(bookings[0].summary, '1 x Dune Part II');
      expect(bookings[0].total, 7.5);
    }
    expect(find.text('Booking #1001'), findsOneWidget);
  });
}
