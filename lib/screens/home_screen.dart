import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/budget_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/trip_provider.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_title.dart';
import '../widgets/trip_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TripProvider trips = context.watch<TripProvider>();
    final Trip? next = trips.nextTrip;
    final String totalSpent = Formatters.money(
      context.watch<BudgetProvider>().totalSpent(trips.trips),
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: <Widget>[
            Text(
              DateFormat('EEEE, d MMMM').format(DateTime.now()).toUpperCase(),
              style: theme.textTheme.labelMedium?.copyWith(
                letterSpacing: 1.2,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Hello, ${context.watch<ThemeProvider>().user.displayName}',
              key: const Key('greeting'),
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 18),
            _PlanCard(onTap: () => context.push('/trips/new')),
            const SizedBox(height: 14),
            _StatTile(
              icon: Icons.luggage_outlined,
              label: 'Trips created',
              value: '${trips.trips.length}',
            ),
            const SizedBox(height: 10),
            _StatTile(
              key: const Key('totalExpensesTile'),
              icon: Icons.payments_outlined,
              label: 'Total expenses',
              value: totalSpent,
            ),
            const SectionTitle(title: 'Next trip'),
            if (next == null)
              const Card(
                child: EmptyState(
                  icon: Icons.flight_takeoff_rounded,
                  title: 'No upcoming trips',
                  message: 'Your next trip will appear here.',
                ),
              )
            else
              TripCard(
                trip: next,
                onTap: () => context.go('/trips/${next.id}'),
              ),
            const SizedBox(height: 18),
            const _EssentialsBanner(),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    return Card(
      key: const Key('planTripCard'),
      color: colors.primary,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Plan a new trip',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colors.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Destination, dates and budget.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onPrimary.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              CircleAvatar(
                radius: 24,
                backgroundColor: colors.onPrimary,
                foregroundColor: colors.primary,
                child: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: <Widget>[
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: theme.textTheme.titleLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EssentialsBanner extends StatelessWidget {
  const _EssentialsBanner();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return Card(
      key: const Key('essentialsBanner'),
      color: colors.primaryContainer,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/essentials'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                radius: 26,
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                child: const Icon(Icons.shopping_bag_outlined),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Travel essentials',
                      style: text.titleMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Sunglasses, bags and chargers for your trip',
                      style: text.bodyMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward, color: colors.onPrimaryContainer),
            ],
          ),
        ),
      ),
    );
  }
}
