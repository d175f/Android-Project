import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripplanner/app.dart';
import 'package:tripplanner/models/expense.dart';
import 'package:tripplanner/models/itinerary_item.dart';
import 'package:tripplanner/models/trip.dart';
import 'package:tripplanner/providers/budget_provider.dart';
import 'package:tripplanner/providers/theme_provider.dart';
import 'package:tripplanner/providers/trip_provider.dart';
import 'package:tripplanner/services/json_storage_service.dart';
import 'package:tripplanner/utils/constants.dart';

import 'helpers.dart';

Future<Trip> addTrip(TripProvider trips, {double budget = 100000}) {
  return trips.addTrip(
    name: 'Roman holiday',
    destination: 'Rome, Italy',
    startDate: DateTime(2027, 5, 1),
    endDate: DateTime(2027, 5, 3),
    budget: budget,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a new user starts with empty lists', () async {
    final InitialData data = await loadInitialData(MemoryStorage());
    expect(data.trips, isEmpty);
    expect(data.expenses, isEmpty);
    expect(data.itinerary, isEmpty);
    expect(data.user.name, isEmpty);
  });

  group('TripProvider', () {
    test('create, edit and delete are saved to trips.json', () async {
      final MemoryStorage storage = MemoryStorage();
      final TripProvider trips = TripProvider(storage: storage);

      final Trip a = await addTrip(trips);
      final Trip b = await addTrip(trips);
      expect(<int>[a.id, b.id], <int>[1, 2]);
      expect(
        (storage.files[AppConstants.tripsFile]! as List<Object?>).length,
        2,
      );

      await trips.updateTrip(a.copyWith(name: 'Rome again', budget: 250000));
      expect(trips.byId(1)!.name, 'Rome again');
      expect(trips.byId(1)!.budget, 250000);

      await trips.deleteTrip(1);
      expect(trips.byId(1), isNull);
      expect((await TripProvider.loadTrips(storage)).single.id, 2);
    });

    test(
      'itinerary CRUD, sorting by date and time and removal with the trip',
      () async {
        final TripProvider trips = TripProvider(storage: MemoryStorage());
        final Trip trip = await addTrip(trips);
        final Trip other = await addTrip(trips);

        final ItineraryItem dinner = await trips.addActivity(
          tripId: trip.id,
          title: 'Dinner',
          date: DateTime(2027, 5, 2),
          startTime: '19:00',
        );
        await trips.addActivity(
          tripId: trip.id,
          title: 'Colosseum',
          date: DateTime(2027, 5, 1),
          startTime: '14:00',
          endTime: '16:00',
        );
        await trips.addActivity(
          tripId: trip.id,
          title: 'Forum',
          date: DateTime(2027, 5, 1),
          startTime: '09:30',
        );
        await trips.addActivity(
          tripId: other.id,
          title: 'Other trip',
          date: DateTime(2027, 5, 1),
          startTime: '08:00',
        );

        expect(
          trips.itineraryFor(trip.id).map((ItineraryItem i) => i.title),
          <String>['Forum', 'Colosseum', 'Dinner'],
        );
        expect(trips.itineraryByDate(trip.id).keys, <DateTime>[
          DateTime(2027, 5, 1),
          DateTime(2027, 5, 2),
        ]);

        await trips.updateActivity(
          dinner.copyWith(date: DateTime(2027, 4, 30), note: 'Early'),
        );
        expect(trips.itineraryFor(trip.id).first.title, 'Dinner');

        await trips.deleteActivity(dinner.id);
        expect(trips.itineraryFor(trip.id).length, 2);

        await trips.deleteTrip(trip.id);
        expect(trips.itineraryFor(trip.id), isEmpty);
        expect(trips.itineraryFor(other.id).single.title, 'Other trip');
      },
    );
  });

  group('BudgetProvider', () {
    test(
      'totals, remaining, progress and categories update automatically',
      () async {
        final TripProvider trips = TripProvider(storage: MemoryStorage());
        final BudgetProvider budget = BudgetProvider(storage: MemoryStorage());
        final Trip trip = await addTrip(trips, budget: 100000);

        final Expense hotel = await budget.addExpense(
          tripId: trip.id,
          title: 'Hotel',
          category: ExpenseCategory.accommodation,
          amount: 60000,
          date: DateTime(2027, 5, 1),
        );
        await budget.addExpense(
          tripId: trip.id,
          title: 'Pizza',
          category: ExpenseCategory.food,
          amount: 7000,
          date: DateTime(2027, 5, 1),
        );
        await budget.addExpense(
          tripId: trip.id,
          title: 'Gelato',
          category: ExpenseCategory.food,
          amount: 3000,
          date: DateTime(2027, 5, 2),
        );
        await budget.addExpense(
          tripId: 99,
          title: 'Other trip',
          category: ExpenseCategory.food,
          amount: 50000,
          date: DateTime(2027, 5, 2),
        );

        expect(budget.spentFor(trip.id), 70000);
        expect(budget.remainingFor(trip), 30000);
        expect(budget.progressFor(trip), closeTo(0.7, 1e-9));
        expect(budget.byCategory(trip.id)[ExpenseCategory.food], 10000);
        expect(
          budget.forTrip(trip.id).every((Expense e) => e.tripId == trip.id),
          isTrue,
        );
        expect(
          budget.forTrip(trip.id, category: ExpenseCategory.food).length,
          2,
        );

        await budget.updateExpense(hotel.copyWith(amount: 110000));
        expect(budget.remainingFor(trip), -20000);

        await budget.deleteExpense(hotel.id);
        expect(budget.spentFor(trip.id), 10000);
        expect(budget.remainingFor(trip), 90000);

        await budget.deleteForTrip(trip.id);
        expect(budget.forTrip(trip.id), isEmpty);
        expect(budget.spentFor(99), 50000);
      },
    );

    test('a zero budget does not divide by zero', () async {
      final TripProvider trips = TripProvider(storage: MemoryStorage());
      final BudgetProvider budget = BudgetProvider(storage: MemoryStorage());
      final Trip trip = await addTrip(trips, budget: 0);
      expect(budget.progressFor(trip), 0);
      await budget.addExpense(
        tripId: trip.id,
        title: 'Taxi',
        category: ExpenseCategory.transport,
        amount: 500,
        date: DateTime(2027, 5, 1),
      );
      expect(budget.progressFor(trip), 1);
      expect(budget.progressFor(trip).isFinite, isTrue);
    });

    test('total spent is summed across all trips', () async {
      final TripProvider trips = TripProvider(storage: MemoryStorage());
      final BudgetProvider budget = BudgetProvider(storage: MemoryStorage());
      final Trip first = await addTrip(trips);
      final Trip second = await addTrip(trips);
      await budget.addExpense(
        tripId: first.id,
        title: 'A',
        category: ExpenseCategory.other,
        amount: 1000,
        date: DateTime(2027, 5, 1),
      );
      await budget.addExpense(
        tripId: second.id,
        title: 'B',
        category: ExpenseCategory.other,
        amount: 40000,
        date: DateTime(2027, 6, 1),
      );
      expect(budget.totalSpent(trips.trips), 41000);
      expect(budget.totalSpent(<Trip>[first]), 1000);
    });

    test('trip search matches name and destination', () async {
      final TripProvider trips = TripProvider(storage: MemoryStorage());
      await addTrip(trips);
      await trips.addTrip(
        name: 'Ski weekend',
        destination: 'Almaty, Kazakhstan',
        startDate: DateTime(2027, 2, 1),
        endDate: DateTime(2027, 2, 2),
        budget: 80000,
      );
      expect(trips.search('ski').single.name, 'Ski weekend');
      expect(trips.search('ALMATY').length, 1);
      expect(trips.search('').length, 2);
      expect(trips.search('zzz'), isEmpty);
    });
  });

  group('JSON files and restart', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('tripplanner_test'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('everything is restored after the app is reopened', () async {
      final JsonStorageService storage = JsonStorageService(baseDirectory: dir);
      final InitialData first = await loadInitialData(storage);
      expect(first.trips, isEmpty);

      final TripProvider trips = TripProvider(storage: storage);
      final BudgetProvider budget = BudgetProvider(storage: storage);
      final ThemeProvider settings = ThemeProvider(storage: storage);
      final Trip trip = await addTrip(trips);
      await trips.addActivity(
        tripId: trip.id,
        title: 'Forum walk',
        date: DateTime(2027, 5, 1),
        startTime: '10:00',
      );
      await budget.addExpense(
        tripId: trip.id,
        title: 'Tickets',
        category: ExpenseCategory.activities,
        amount: 9000,
        date: DateTime(2027, 5, 1),
      );
      await settings.setDarkMode(true);
      await settings.updateName('Aigerim');

      for (final String file in <String>[
        'trips.json',
        'expenses.json',
        'itinerary.json',
        'user.json',
        'settings.json',
      ]) {
        expect(
          File('${dir.path}/${AppConstants.dataFolder}/$file').existsSync(),
          isTrue,
          reason: file,
        );
      }

      final InitialData second = await loadInitialData(
        JsonStorageService(baseDirectory: dir),
      );
      expect(second.trips.single.name, 'Roman holiday');
      expect(second.itinerary.single.title, 'Forum walk');
      expect(second.expenses.single.amount, 9000);
      expect(second.expenses.single.tripId, second.trips.single.id);
      expect(second.themeMode, ThemeMode.dark);
      expect(second.user.name, 'Aigerim');
    });

    test('a broken settings file falls back to the light theme', () async {
      final Directory data = Directory('${dir.path}/${AppConstants.dataFolder}')
        ..createSync(recursive: true);
      File('${data.path}/settings.json').writeAsStringSync('{not json');
      expect(
        await ThemeProvider.loadSavedMode(
          JsonStorageService(baseDirectory: dir),
        ),
        ThemeMode.light,
      );
    });
  });
}
