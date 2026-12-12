import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/budget_provider.dart';
import '../providers/trip_provider.dart';
import '../utils/trip_actions.dart';
import '../widgets/budget_summary.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_title.dart';
import '../widgets/trip_card.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TripProvider provider = context.watch<TripProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      floatingActionButton: provider.trips.isEmpty
          ? null
          : FloatingActionButton.extended(
              heroTag: 'newTrip',
              onPressed: () => context.push('/trips/new'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New trip'),
            ),
      body: provider.trips.isEmpty
          ? EmptyState(
              icon: Icons.luggage_outlined,
              title: 'No trips yet',
              message:
                  'Create your first trip: choose a destination, dates '
                  'and a budget.',
              action: FilledButton.icon(
                key: const Key('emptyCreateTrip'),
                onPressed: () => context.push('/trips/new'),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Create a trip'),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              children: <Widget>[
                for (final TripStatus status in <TripStatus>[
                  TripStatus.ongoing,
                  TripStatus.upcoming,
                  TripStatus.completed,
                ])
                  ..._section(context, status, provider.withStatus(status)),
              ],
            ),
    );
  }

  List<Widget> _section(
    BuildContext context,
    TripStatus status,
    List<Trip> trips,
  ) {
    if (trips.isEmpty) return <Widget>[];
    return <Widget>[
      SectionTitle(title: '${status.label} · ${trips.length}'),
      for (final Trip trip in trips)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Dismissible(
            key: ValueKey<int>(trip.id),
            direction: DismissDirection.endToStart,
            confirmDismiss: (_) => confirmDeleteTrip(context, trip),
            onDismissed: (_) => deleteTripEverywhere(context, trip),
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.delete_outline_rounded),
            ),
            child: TripCard(
              trip: trip,
              onTap: () => context.go('/trips/${trip.id}'),
              footer: BudgetSummary(
                budget: trip.budget,
                spent: context.watch<BudgetProvider>().spentFor(trip.id),
                compact: true,
              ),
            ),
          ),
        ),
    ];
  }
}
