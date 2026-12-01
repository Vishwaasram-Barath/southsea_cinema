import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:southsea_cinema/models/booking.dart';

const Movie testMovie = Movie(
  id: 't1',
  title: 'Test Film',
  ageRating: 'PG',
  synopsis: 'A test film.',
  screeningTime: 'Friday 18:00',
  imagePath: 'assets/images/test.jpeg',
  price: 7.5,
);

Future<void> showBasketView(WidgetTester tester) async {
  await tester.runAsync(() async {
    await tester.pumpWidget(const MaterialApp(home: BasketView()));
    await tester.pumpAndSettle();
  });
  await tester.pump();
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
    BasketRepository.instance.clear();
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

  testWidgets('shows the empty message when the basket has no tickets',
      (WidgetTester tester) async {
    await showBasketView(tester);

    expect(find.text('Your basket is empty'), findsOneWidget);
    expect(find.text('Checkout'), findsNothing);
  });

  testWidgets('shows ticket lines and removes one when delete is pressed',
      (WidgetTester tester) async {
    BasketRepository.instance.addItem(
      const BasketItem(movie: testMovie, quantity: 2),
    );

    await showBasketView(tester);

    expect(find.text('Your basket'), findsOneWidget);
    expect(find.text('2 x Test Film'), findsOneWidget);
    expect(find.text('£15.00'), findsWidgets);
    expect(find.text('Checkout'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump();

    expect(find.text('Your basket is empty'), findsOneWidget);
    expect(BasketRepository.instance.getItems(), isEmpty);
  });

  testWidgets('checkout clears the basket and shows a confirmation',
      (WidgetTester tester) async {
    BasketRepository.instance.addItem(
      const BasketItem(movie: testMovie, quantity: 1),
    );

    await showBasketView(tester);
    await tapCheckout(tester);

    expect(find.text('Your basket is empty'), findsOneWidget);
    expect(
      find.textContaining('Thanks, your tickets are booked'),
      findsOneWidget,
    );
    expect(BasketRepository.instance.getItems(), isEmpty);
  });
  testWidgets('Checkout saves a booking and lists it below the basket',
      (WidgetTester tester) async {
    BasketRepository.instance.addItem(
      const BasketItem(movie: testMovie, quantity: 2),
    );

    await showBasketView(tester);
    await tapCheckout(tester);

    final List<Booking>? bookings = await tester.runAsync(() async {
      return await CinemaDatabase.instance.getAllBookings();
    });

    expect(bookings, isNotNull);
    if (bookings != null) {
      expect(bookings.length, 1);
      expect(bookings[0].bookingNumber, 1001);
      expect(bookings[0].summary, '2 x Test Film');
      expect(bookings[0].total, 15.0);
    }
    expect(BasketRepository.instance.getItems(), isEmpty);
    expect(
      find.text('Thanks, your tickets are booked (booking 1001)'),
      findsOneWidget,
    );
    expect(find.text('Booking #1001'), findsOneWidget);
    expect(find.text('2 x Test Film'), findsOneWidget);
  });

  testWidgets('Past bookings are listed newest first',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      await CinemaDatabase.instance.insertBooking(
        const Booking(
          bookingNumber: 1001,
          summary: '1 x Test Film',
          total: 7.5,
          date: '01/01/2026 10:00',
        ),
      );
      await CinemaDatabase.instance.insertBooking(
        const Booking(
          bookingNumber: 1002,
          summary: '2 x Test Film',
          total: 15.0,
          date: '02/01/2026 11:00',
        ),
      );
    });

    await showBasketView(tester);

    expect(find.text('Booking #1002'), findsOneWidget);
    expect(find.text('Booking #1001'), findsOneWidget);
    final double newestY = tester.getTopLeft(find.text('Booking #1002')).dy;
    final double oldestY = tester.getTopLeft(find.text('Booking #1001')).dy;
    expect(newestY, lessThan(oldestY));
  });

  testWidgets('shows a message when there are no past bookings',
      (WidgetTester tester) async {
    await showBasketView(tester);

    expect(find.text('Past bookings'), findsOneWidget);
    expect(find.text('No bookings yet'), findsOneWidget);
  });

  testWidgets('Checkout keeps the basket when saving fails',
      (WidgetTester tester) async {
    BasketRepository.instance.addItem(
      const BasketItem(movie: testMovie, quantity: 2),
    );

    await tester.runAsync(() async {
      final Database database = await CinemaDatabase.instance.database;
      await database.execute('DROP TABLE bookings');
    });

    await showBasketView(tester);
    await tapCheckout(tester);

    expect(BasketRepository.instance.getItems().length, 1);
    expect(find.text('2 x Test Film'), findsOneWidget);
    expect(find.textContaining('Could not save your booking'), findsOneWidget);
  });
  testWidgets('Deleting the middle film leaves the other two',
      (WidgetTester tester) async {
    const Movie filmOne = Movie(
      id: 't1',
      title: 'Film One',
      ageRating: 'PG',
      synopsis: 'First test film.',
      screeningTime: 'Friday 18:00',
      imagePath: 'assets/images/test.jpeg',
      price: 7.5,
    );
    const Movie filmTwo = Movie(
      id: 't2',
      title: 'Film Two',
      ageRating: 'PG',
      synopsis: 'Second test film.',
      screeningTime: 'Friday 20:00',
      imagePath: 'assets/images/test.jpeg',
      price: 7.5,
    );
    const Movie filmThree = Movie(
      id: 't3',
      title: 'Film Three',
      ageRating: 'PG',
      synopsis: 'Third test film.',
      screeningTime: 'Saturday 18:00',
      imagePath: 'assets/images/test.jpeg',
      price: 7.5,
    );

    BasketRepository.instance.addItem(
      const BasketItem(movie: filmOne, quantity: 1),
    );
    BasketRepository.instance.addItem(
      const BasketItem(movie: filmTwo, quantity: 1),
    );
    BasketRepository.instance.addItem(
      const BasketItem(movie: filmThree, quantity: 1),
    );

    await showBasketView(tester);

    expect(find.text('1 x Film One'), findsOneWidget);
    expect(find.text('1 x Film Two'), findsOneWidget);
    expect(find.text('1 x Film Three'), findsOneWidget);

    await tester.tap(find.byKey(const Key('delete_t2')));
    await tester.pump();

    expect(find.text('1 x Film One'), findsOneWidget);
    expect(find.text('1 x Film Two'), findsNothing);
    expect(find.text('1 x Film Three'), findsOneWidget);
    expect(BasketRepository.instance.getItems().length, 2);
  });
}
