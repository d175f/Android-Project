import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripplanner/utils/constants.dart';

import 'helpers.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  String location = '/home',
  MemoryStorage? storage,
  http.Client? client,
}) async {
  usePhoneScreen(tester);
  await tester.pumpWidget(
    await buildTestApp(
      storage: storage,
      initialLocation: location,
      client: client,
    ),
  );
  await tester.pumpAndSettle();
}

MemoryStorage storageWithTrip({double budget = 100000}) {
  return MemoryStorage(<String, Object>{
    AppConstants.tripsFile: <Object>[tripJson(1, budget: budget)],
  });
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> openTab(WidgetTester tester, IconData icon) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.byIcon(icon),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> pickDay(
  WidgetTester tester,
  Key field,
  String day, {
  bool nextMonth = false,
}) async {
  await tapVisible(tester, find.byKey(field));
  if (nextMonth) {
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text(day).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('new user sees empty states', (tester) async {
    await pumpApp(tester);
    expect(find.text('Hello, traveller'), findsOneWidget);
    expect(find.text('No upcoming trips'), findsOneWidget);
    await openTab(tester, Icons.luggage_outlined);
    expect(find.text('No trips yet'), findsOneWidget);
  });

  testWidgets('create a trip through the form', (tester) async {
    final MemoryStorage storage = MemoryStorage();
    await pumpApp(tester, location: '/trips/new', storage: storage);

    await tester.enterText(
      find.byKey(const Key('tripNameField')),
      'Tokyo food tour',
    );
    await tester.enterText(
      find.byKey(const Key('tripDestinationField')),
      'Tokyo, Japan',
    );
    await pickDay(tester, const Key('tripStartField'), '10', nextMonth: true);
    await pickDay(tester, const Key('tripEndField'), '16');
    await tester.enterText(find.byKey(const Key('tripBudgetField')), '450000');
    await tapVisible(tester, find.byKey(const Key('saveTripButton')));

    expect(find.text('Tokyo food tour'), findsOneWidget);
    expect(find.textContaining('7 days'), findsOneWidget);
    final List<Object?> saved =
        storage.files[AppConstants.tripsFile]! as List<Object?>;
    expect((saved.single! as Map<String, dynamic>)['budget'], 450000);
  });

  testWidgets('trip form validation', (tester) async {
    await pumpApp(tester, location: '/trips/new');
    await tapVisible(tester, find.byKey(const Key('saveTripButton')));
    expect(find.text('Trip name is required'), findsOneWidget);
    expect(find.text('Destination is required'), findsOneWidget);
    expect(find.text('Budget is required'), findsOneWidget);
    expect(find.text('Choose the start and end dates'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('tripBudgetField')), '-5');
    await pickDay(tester, const Key('tripStartField'), '10', nextMonth: true);
    await pickDay(tester, const Key('tripEndField'), '5');
    await tapVisible(tester, find.byKey(const Key('saveTripButton')));
    expect(find.text('Budget cannot be negative'), findsOneWidget);
    expect(
      find.text('End date cannot be earlier than start date'),
      findsOneWidget,
    );
  });

  testWidgets('adding an expense updates every screen', (tester) async {
    await pumpApp(
      tester,
      location: '/trips/1/expenses',
      storage: storageWithTrip(),
    );
    await tester.tap(find.text('Add expense'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('expenseTitleField')),
      'Flight tickets',
    );
    await tester.enterText(find.byKey(const Key('expenseAmountField')), '0');
    await tapVisible(tester, find.byKey(const Key('saveExpenseButton')));
    expect(find.text('Amount must be greater than 0'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('expenseAmountField')),
      '40000',
    );
    await tapVisible(tester, find.text('Flights'));
    await tapVisible(tester, find.byKey(const Key('saveExpenseButton')));
    expect(find.text('Flight tickets'), findsOneWidget);
    expect(find.text('60 000 ₸'), findsOneWidget);

    await openTab(tester, Icons.account_balance_wallet_outlined);
    expect(find.text('40 000 ₸'), findsWidgets);
    expect(find.textContaining('Roman holiday'), findsWidgets);

    await openTab(tester, Icons.home_outlined);
    expect(find.byKey(const Key('totalExpensesTile')), findsOneWidget);
    expect(find.text('40 000 ₸'), findsOneWidget);
  });

  testWidgets('edit and delete an expense', (tester) async {
    final MemoryStorage storage = storageWithTrip();
    storage.files[AppConstants.expensesFile] = <Object>[
      <String, dynamic>{
        'id': 1,
        'tripId': 1,
        'title': 'Taxi',
        'category': 'transport',
        'amount': 5000,
        'date': DateTime(2027, 1, 1).toIso8601String(),
        'note': '',
      },
    ];
    await pumpApp(tester, location: '/trips/1/expenses/1', storage: storage);
    await tester.enterText(find.byKey(const Key('expenseAmountField')), '7000');
    await tapVisible(tester, find.byKey(const Key('saveExpenseButton')));
    expect(find.text('93 000 ₸'), findsOneWidget);

    await tester.tap(find.text('Taxi'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete expense'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Taxi'), findsNothing);
    expect(storage.files[AppConstants.expensesFile], isEmpty);
  });

  testWidgets('add an activity to the itinerary', (tester) async {
    await pumpApp(
      tester,
      location: '/trips/1/itinerary',
      storage: storageWithTrip(),
    );
    expect(find.text('No activities yet'), findsOneWidget);
    await tester.tap(find.text('Add activity'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('activityTitleField')),
      'Visit the Colosseum',
    );
    await tester.tap(find.byKey(const Key('saveActivityButton')));
    await tester.pumpAndSettle();
    expect(find.text('Visit the Colosseum'), findsOneWidget);
    expect(find.textContaining('Day 1'), findsOneWidget);
    expect(find.text('09:00'), findsOneWidget);
  });

  testWidgets('end time must be later than start time', (tester) async {
    final MemoryStorage storage = storageWithTrip();
    await pumpApp(tester, location: '/trips/1/itinerary/new', storage: storage);
    await tester.enterText(
      find.byKey(const Key('activityTitleField')),
      'Museum',
    );
    await tapVisible(tester, find.byKey(const Key('endTimeField')));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('saveActivityButton')));
    expect(find.text('End time must be later than start time'), findsOneWidget);
    expect(storage.files[AppConstants.itineraryFile], isNull);

    await tapVisible(tester, find.byTooltip('Clear end time'));
    await tapVisible(tester, find.byKey(const Key('saveActivityButton')));
    final List<Object?> saved =
        storage.files[AppConstants.itineraryFile]! as List<Object?>;
    final Map<String, dynamic> item = saved.single! as Map<String, dynamic>;
    expect(item['startTime'], '09:00');
    expect(item['endTime'], isNull);
  });

  testWidgets('deleting a trip removes its expenses', (tester) async {
    final MemoryStorage storage = storageWithTrip();
    storage.files[AppConstants.expensesFile] = <Object>[
      <String, dynamic>{
        'id': 1,
        'tripId': 1,
        'title': 'Taxi',
        'category': 'transport',
        'amount': 5000,
        'date': DateTime(2027, 1, 1).toIso8601String(),
        'note': '',
      },
    ];
    await pumpApp(tester, location: '/trips/1', storage: storage);
    await tester.tap(find.byTooltip('Delete trip'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('No trips yet'), findsOneWidget);
    expect(storage.files[AppConstants.tripsFile], isEmpty);
    expect(storage.files[AppConstants.expensesFile], isEmpty);
  });

  testWidgets('Travel Essentials from Home: error, Retry, success', (
    tester,
  ) async {
    bool online = false;
    final MockClient store = fakeApi();
    final MockClient client = MockClient((request) async {
      if (!online) return http.Response('down', 503);
      return store.get(request.url);
    });
    await pumpApp(tester, client: client);
    await tester.scrollUntilVisible(
      find.byKey(const Key('essentialsBanner')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapVisible(tester, find.byKey(const Key('essentialsBanner')));
    expect(find.text('Something went wrong'), findsOneWidget);

    online = true;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Classic Sunglasses'), findsOneWidget);
    expect(find.text('12 500 ₸'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Mobile Accessories'));
    await tester.pumpAndSettle();
    expect(find.text('Classic Sunglasses'), findsNothing);
    expect(find.text('Travel Charger'), findsOneWidget);

    await tester.tap(find.text('Travel Charger'));
    await tester.pumpAndSettle();
    expect(find.text('Description'), findsOneWidget);
    expect(find.text('9 995 ₸'), findsOneWidget);
  });

  testWidgets('My Trips search waits for the debounce', (tester) async {
    final MemoryStorage storage = MemoryStorage(<String, Object>{
      AppConstants.tripsFile: <Object>[
        tripJson(1),
        tripJson(2, name: 'Ski weekend', fromDays: 40, toDays: 42),
      ],
    });
    await pumpApp(tester, location: '/trips', storage: storage);
    expect(find.text('Ski weekend'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('tripSearchField')), 'ski');
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Roman holiday'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Roman holiday'), findsNothing);
    expect(find.text('Ski weekend'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('tripSearchField')), 'zzz');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Nothing found'), findsOneWidget);
  });

  testWidgets('dark mode and name are saved and shown', (tester) async {
    final MemoryStorage storage = MemoryStorage();
    await pumpApp(tester, location: '/profile', storage: storage);
    await tester.tap(find.byKey(const Key('darkModeSwitch')));
    await tester.pumpAndSettle();
    expect(storage.files[AppConstants.settingsFile], <String, dynamic>{
      'themeMode': 'dark',
    });

    await tester.tap(find.byKey(const Key('editNameButton')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('nameField')), 'Aigerim');
    await tester.tap(find.byKey(const Key('saveNameButton')));
    await tester.pumpAndSettle();
    await openTab(tester, Icons.home_outlined);
    expect(find.text('Hello, Aigerim'), findsOneWidget);
  });

  testWidgets('PIN protects editing the name', (tester) async {
    await pumpApp(tester, location: '/profile');
    await tester.tap(find.byKey(const Key('pinButton')));
    await tester.pumpAndSettle();
    for (int i = 0; i < 2; i++) {
      await tester.enterText(find.byKey(const Key('pinField')), '1234');
      await tester.tap(find.byKey(const Key('pinOkButton')));
      await tester.pumpAndSettle();
    }
    expect(find.text('PIN saved in secure storage'), findsOneWidget);

    await tester.tap(find.byKey(const Key('editNameButton')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pinField')), '0000');
    await tester.tap(find.byKey(const Key('pinOkButton')));
    await tester.pumpAndSettle();
    expect(find.text('Wrong PIN'), findsOneWidget);
    expect(find.byKey(const Key('nameField')), findsNothing);
  });

  group('deep links', () {
    testWidgets('tripplanner://trip/1 opens the trip', (tester) async {
      await pumpApp(tester, storage: storageWithTrip());
      await tester.binding.handlePushRoute('tripplanner://trip/1');
      await tester.pumpAndSettle();
      expect(find.text('Roman holiday'), findsOneWidget);
      expect(find.text('Trip'), findsOneWidget);
    });

    testWidgets('tripplanner://trip/5 for a missing trip', (tester) async {
      await pumpApp(tester);
      await tester.binding.handlePushRoute('tripplanner://trip/5');
      await tester.pumpAndSettle();
      expect(find.text('This trip does not exist.'), findsOneWidget);
    });

    testWidgets('narxoz://store/product/12 opens the product', (tester) async {
      await pumpApp(tester);
      await tester.binding.handlePushRoute('narxoz://store/product/12');
      await tester.pumpAndSettle();
      expect(find.text('Travel Charger'), findsOneWidget);
      expect(find.text('9 995 ₸'), findsOneWidget);
    });
  });

  testWidgets('no overflow on a small screen with large text', (tester) async {
    const List<String> routes = <String>[
      '/home',
      '/trips',
      '/trips/new',
      '/trips/1',
      '/trips/1/edit',
      '/trips/1/expenses',
      '/trips/1/expenses/new',
      '/trips/1/itinerary',
      '/trips/1/itinerary/new',
      '/trips/1/itinerary/1',
      '/essentials',
      '/store/product/12',
      '/budget',
      '/profile',
    ];
    for (final String route in routes) {
      usePhoneScreen(tester, size: const Size(320, 568));
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final MemoryStorage storage = storageWithTrip();
      storage.files[AppConstants.expensesFile] = <Object>[
        <String, dynamic>{
          'id': 1,
          'tripId': 1,
          'title': 'Hotel accommodation for five nights',
          'category': 'accommodation',
          'amount': 1250000,
          'date': DateTime(2027, 1, 1).toIso8601String(),
          'note': '',
        },
      ];
      storage.files[AppConstants.itineraryFile] = <Object>[
        <String, dynamic>{
          'id': 1,
          'tripId': 1,
          'title': 'Guided walk through the historic centre and markets',
          'date': DateTime.now()
              .add(const Duration(days: 10))
              .toIso8601String(),
          'startTime': '09:30',
          'endTime': '12:45',
          'note': 'Meet at the fountain',
        },
      ];
      await tester.pumpWidget(
        await buildTestApp(storage: storage, initialLocation: route),
      );
      await tester.pumpAndSettle();
      final Object? error = tester.takeException();
      expect(error, isNull, reason: '$route: $error');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
