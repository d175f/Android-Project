import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/activity_form_screen.dart';
import '../screens/budget_screen.dart';
import '../screens/expense_form_screen.dart';
import '../screens/expenses_screen.dart';
import '../screens/essentials_screen.dart';
import '../screens/home_screen.dart';
import '../screens/itinerary_screen.dart';
import '../screens/not_found_screen.dart';
import '../screens/product_details_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/trip_details_screen.dart';
import '../screens/trip_form_screen.dart';
import '../screens/trips_screen.dart';
import '../widgets/shell_scaffold.dart';
import 'deep_link.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> rootKey = GlobalKey<NavigatorState>();

  static GoRouter create({String initialLocation = '/home'}) {
    return GoRouter(
      navigatorKey: rootKey,
      initialLocation: initialLocation,
      errorBuilder: (context, state) => const NotFoundScreen(),
      redirect: (context, state) => redirectFor(state.uri),
      routes: <RouteBase>[
        GoRoute(path: '/', redirect: (context, state) => '/home'),
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => ShellScaffold(shell: shell),
          branches: <StatefulShellBranch>[
            _branch('/home', const HomeScreen()),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: '/trips',
                  builder: (context, state) => const TripsScreen(),
                  routes: <RouteBase>[
                    GoRoute(
                      path: 'new',
                      parentNavigatorKey: rootKey,
                      builder: (context, state) => const TripFormScreen(),
                    ),
                    GoRoute(
                      path: ':id',
                      builder: (context, state) =>
                          TripDetailsScreen(tripId: _id(state)),
                      routes: <RouteBase>[
                        GoRoute(
                          path: 'edit',
                          parentNavigatorKey: rootKey,
                          builder: (context, state) =>
                              TripFormScreen(tripId: _id(state)),
                        ),
                        GoRoute(
                          path: 'itinerary',
                          builder: (context, state) =>
                              ItineraryScreen(tripId: _id(state)),
                          routes: <RouteBase>[
                            GoRoute(
                              path: 'new',
                              parentNavigatorKey: rootKey,
                              builder: (context, state) =>
                                  ActivityFormScreen(tripId: _id(state)),
                            ),
                            GoRoute(
                              path: ':activityId',
                              parentNavigatorKey: rootKey,
                              builder: (context, state) => ActivityFormScreen(
                                tripId: _id(state),
                                activityId: _id(state, 'activityId'),
                              ),
                            ),
                          ],
                        ),
                        GoRoute(
                          path: 'expenses',
                          builder: (context, state) =>
                              ExpensesScreen(tripId: _id(state)),
                          routes: <RouteBase>[
                            GoRoute(
                              path: 'new',
                              parentNavigatorKey: rootKey,
                              builder: (context, state) =>
                                  ExpenseFormScreen(tripId: _id(state)),
                            ),
                            GoRoute(
                              path: ':expenseId',
                              parentNavigatorKey: rootKey,
                              builder: (context, state) => ExpenseFormScreen(
                                tripId: _id(state),
                                expenseId: _id(state, 'expenseId'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            _branch('/budget', const BudgetScreen()),
            _branch('/profile', const ProfileScreen()),
          ],
        ),
        GoRoute(
          path: '/essentials',
          parentNavigatorKey: rootKey,
          builder: (context, state) => const EssentialsScreen(),
        ),
        GoRoute(
          path: '/store/product/:id',
          parentNavigatorKey: rootKey,
          builder: (context, state) => ProductDetailsScreen(
            productId: int.tryParse(state.pathParameters['id'] ?? ''),
          ),
        ),
      ],
    );
  }

  static String? redirectFor(Uri uri) {
    final String? linkPath = deepLinkToPath(uri);
    final String path = Uri.parse(linkPath ?? uri.toString()).path;

    final RegExpMatch? trip = RegExp(r'^/trip/(\d+)$').firstMatch(path);
    if (trip != null) return '/trips/${trip.group(1)}';

    return linkPath;
  }

  static int _id(GoRouterState state, [String name = 'id']) =>
      int.tryParse(state.pathParameters[name] ?? '') ?? -1;

  static StatefulShellBranch _branch(String path, Widget screen) {
    return StatefulShellBranch(
      routes: <RouteBase>[
        GoRoute(path: path, builder: (context, state) => screen),
      ],
    );
  }
}
