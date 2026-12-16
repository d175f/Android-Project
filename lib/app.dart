import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'models/expense.dart';
import 'models/itinerary_item.dart';
import 'models/trip.dart';
import 'models/user.dart';
import 'providers/budget_provider.dart';
import 'providers/product_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/trip_provider.dart';
import 'services/json_storage_service.dart';
import 'services/pin_service.dart';
import 'services/product_api_service.dart';
import 'utils/app_router.dart';
import 'utils/app_theme.dart';
import 'utils/constants.dart';

class InitialData {
  const InitialData({
    required this.themeMode,
    required this.trips,
    required this.expenses,
    required this.itinerary,
    required this.user,
  });

  final ThemeMode themeMode;
  final List<Trip> trips;
  final List<Expense> expenses;
  final List<ItineraryItem> itinerary;
  final User user;
}

Future<InitialData> loadInitialData(JsonStorageService storage) async {
  return InitialData(
    themeMode: await ThemeProvider.loadSavedMode(storage),
    trips: await TripProvider.loadTrips(storage),
    expenses: await BudgetProvider.loadExpenses(storage),
    itinerary: await TripProvider.loadItinerary(storage),
    user: await ThemeProvider.loadUser(storage),
  );
}

class TripPlannerApp extends StatefulWidget {
  const TripPlannerApp({
    super.key,
    required this.initialData,
    required this.storage,
    this.productApi,
    this.pinService,
    this.initialLocation = '/home',
  });

  final InitialData initialData;
  final JsonStorageService storage;
  final ProductApiService? productApi;
  final PinService? pinService;
  final String initialLocation;

  @override
  State<TripPlannerApp> createState() => _TripPlannerAppState();
}

class _TripPlannerAppState extends State<TripPlannerApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = AppRouter.create(initialLocation: widget.initialLocation);
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<PinService>(create: (_) => widget.pinService ?? PinService()),
        ChangeNotifierProvider<TripProvider>(
          create: (_) => TripProvider(
            storage: widget.storage,
            initialTrips: widget.initialData.trips,
            initialItinerary: widget.initialData.itinerary,
          ),
        ),
        ChangeNotifierProvider<BudgetProvider>(
          create: (_) => BudgetProvider(
            storage: widget.storage,
            initialExpenses: widget.initialData.expenses,
          ),
        ),
        ChangeNotifierProvider<ProductProvider>(
          create: (_) =>
              ProductProvider(api: widget.productApi ?? ProductApiService()),
        ),
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider(
            storage: widget.storage,
            initialMode: widget.initialData.themeMode,
            initialUser: widget.initialData.user,
          ),
        ),
      ],
      child: Builder(
        builder: (context) => MaterialApp.router(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: context.watch<ThemeProvider>().themeMode,
          routerConfig: _router,
        ),
      ),
    );
  }
}
