import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/budget_screen.dart';
import '../screens/home_screen.dart';
import '../screens/not_found_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/trips_screen.dart';
import '../widgets/shell_scaffold.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> rootKey = GlobalKey<NavigatorState>();

  static GoRouter create({String initialLocation = '/home'}) {
    return GoRouter(
      navigatorKey: rootKey,
      initialLocation: initialLocation,
      errorBuilder: (context, state) => const NotFoundScreen(),
      routes: <RouteBase>[
        GoRoute(path: '/', redirect: (context, state) => '/home'),
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => ShellScaffold(shell: shell),
          branches: <StatefulShellBranch>[
            _branch('/home', const HomeScreen()),
            _branch('/trips', const TripsScreen()),
            _branch('/budget', const BudgetScreen()),
            _branch('/profile', const ProfileScreen()),
          ],
        ),
      ],
    );
  }

  static StatefulShellBranch _branch(String path, Widget screen) {
    return StatefulShellBranch(
      routes: <RouteBase>[
        GoRoute(path: path, builder: (context, state) => screen),
      ],
    );
  }
}
