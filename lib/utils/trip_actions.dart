import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/budget_provider.dart';
import '../providers/trip_provider.dart';

Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

Future<bool> confirmDeleteTrip(BuildContext context, Trip trip) {
  return confirmDelete(
    context,
    title: 'Delete trip?',
    message: '"${trip.name}" and everything added to it will be deleted.',
  );
}

Future<void> deleteTripEverywhere(BuildContext context, Trip trip) async {
  final TripProvider trips = context.read<TripProvider>();
  final BudgetProvider budget = context.read<BudgetProvider>();
  await trips.deleteTrip(trip.id);
  await budget.deleteForTrip(trip.id);
}

void popOrGo(BuildContext context, String fallback) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}
