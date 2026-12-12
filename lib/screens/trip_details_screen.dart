import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/trip_provider.dart';
import '../utils/formatters.dart';
import '../utils/trip_actions.dart';
import '../widgets/trip_card.dart';
import 'not_found_screen.dart';

class TripDetailsScreen extends StatelessWidget {
  const TripDetailsScreen({super.key, required this.tripId});

  final int tripId;

  @override
  Widget build(BuildContext context) {
    final Trip? trip = context.watch<TripProvider>().byId(tripId);
    if (trip == null) {
      return const NotFoundScreen(message: 'This trip does not exist.');
    }
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => popOrGo(context, '/trips')),
        title: const Text('Trip'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Edit trip',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('/trips/${trip.id}/edit'),
          ),
          IconButton(
            tooltip: 'Delete trip',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              if (!await confirmDeleteTrip(context, trip)) return;
              if (!context.mounted) return;
              context.go('/trips');
              await deleteTripEverywhere(context, trip);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(trip.name, style: theme.textTheme.headlineSmall),
              ),
              const SizedBox(width: 8),
              StatusChip(status: trip.status),
            ],
          ),
          const SizedBox(height: 6),
          _InfoRow(icon: Icons.place_outlined, text: trip.destination),
          _InfoRow(
            icon: Icons.date_range_outlined,
            text:
                '${Formatters.dateRange(trip.startDate, trip.endDate)} · '
                '${Formatters.plural(trip.days, 'day')}',
          ),
          _InfoRow(
            icon: Icons.account_balance_wallet_outlined,
            text: 'Budget ${Formatters.money(trip.budget)}',
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
  }
}
