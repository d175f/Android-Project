import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/itinerary_item.dart';
import '../models/trip.dart';
import '../providers/trip_provider.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import 'not_found_screen.dart';

class ItineraryScreen extends StatelessWidget {
  const ItineraryScreen({super.key, required this.tripId});

  final int tripId;

  String _dayTitle(Trip trip, DateTime date) {
    if (date.isBefore(trip.startDate) || date.isAfter(trip.endDate)) {
      return 'Outside trip dates';
    }
    return 'Day ${date.difference(trip.startDate).inDays + 1}';
  }

  @override
  Widget build(BuildContext context) {
    final TripProvider provider = context.watch<TripProvider>();
    final Trip? trip = provider.byId(tripId);
    if (trip == null) {
      return const NotFoundScreen(message: 'This trip does not exist.');
    }
    final ThemeData theme = Theme.of(context);
    final Map<DateTime, List<ItineraryItem>> days = provider.itineraryByDate(
      trip.id,
    );
    final List<DateTime> dates = days.keys.toList();

    return Scaffold(
      appBar: AppBar(title: Text('Itinerary · ${trip.name}')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'addActivity',
        onPressed: () => context.push('/trips/${trip.id}/itinerary/new'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add activity'),
      ),
      body: dates.isEmpty
          ? const EmptyState(
              icon: Icons.event_note_outlined,
              title: 'No activities yet',
              message: 'Plan what you want to do on each day of the trip.',
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              itemCount: dates.length,
              itemBuilder: (context, index) {
                final DateTime date = dates[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                          child: Text(
                            '${_dayTitle(trip, date)} · '
                            '${Formatters.weekday(date)}',
                            style: theme.textTheme.titleMedium?.merge(
                              AppTheme.serifBold,
                            ),
                          ),
                        ),
                        for (final ItineraryItem item in days[date]!)
                          Dismissible(
                            key: ValueKey<int>(item.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              color: theme.colorScheme.errorContainer,
                              child: const Icon(Icons.delete_outline_rounded),
                            ),
                            onDismissed: (_) => context
                                .read<TripProvider>()
                                .deleteActivity(item.id),
                            child: ListTile(
                              leading: Icon(
                                Icons.schedule_rounded,
                                color: theme.colorScheme.primary,
                              ),
                              title: Text(item.title),
                              subtitle: Text(
                                item.note.isEmpty
                                    ? item.timeRange
                                    : '${item.timeRange} · ${item.note}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap: () => context.push(
                                '/trips/${trip.id}/itinerary/${item.id}',
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
