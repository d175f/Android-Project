import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'models/trip.dart';
import 'providers/theme_provider.dart';
import 'providers/trip_provider.dart';
import 'services/json_storage_service.dart';
import 'utils/app_router.dart';
import 'utils/app_theme.dart';
import 'utils/constants.dart';

class InitialData {
  const InitialData({required this.themeMode, required this.trips});

  final ThemeMode themeMode;
  final List<Trip> trips;
}

Future<InitialData> loadInitialData(JsonStorageService storage) async {
  return InitialData(
    themeMode: await ThemeProvider.loadSavedMode(storage),
    trips: await TripProvider.loadTrips(storage),
  );
}

class TripPlannerApp extends StatefulWidget {
  const TripPlannerApp({
    super.key,
    required this.initialData,
    required this.storage,
    this.initialLocation = '/home',
  });

  final InitialData initialData;
  final JsonStorageService storage;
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
        ChangeNotifierProvider<TripProvider>(
          create: (_) => TripProvider(
            storage: widget.storage,
            initialTrips: widget.initialData.trips,
          ),
        ),
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider(
            storage: widget.storage,
            initialMode: widget.initialData.themeMode,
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
