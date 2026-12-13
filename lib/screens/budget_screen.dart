import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/expense.dart';
import '../models/trip.dart';
import '../providers/budget_provider.dart';
import '../providers/trip_provider.dart';
import '../utils/formatters.dart';
import '../widgets/budget_summary.dart';
import '../widgets/empty_state.dart';
import '../widgets/expense_tile.dart';
import '../widgets/section_title.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<Trip> trips = context.watch<TripProvider>().trips;
    final BudgetProvider budget = context.watch<BudgetProvider>();
    final Map<int, Trip> tripById = <int, Trip>{
      for (final Trip t in trips) t.id: t,
    };
    final List<Expense> expenses = budget.expenses
        .where((Expense e) => tripById.containsKey(e.tripId))
        .toList();
    final double spent = budget.totalSpent(trips);

    return Scaffold(
      appBar: AppBar(title: const Text('Budget')),
      body: trips.isEmpty
          ? EmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Nothing to count yet',
              message: 'Create a trip and add expenses to see your budget.',
              action: FilledButton.icon(
                onPressed: () => context.push('/trips/new'),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Create a trip'),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: <Widget>[
                Card(
                  key: const Key('totalSpentCard'),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Total spent on all trips',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          Formatters.money(spent),
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${Formatters.plural(expenses.length, 'expense')} in '
                          '${Formatters.plural(trips.length, 'trip')}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SectionTitle(title: 'By trip'),
                for (final Trip trip in trips)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => context.push('/trips/${trip.id}/expenses'),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                trip.name,
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              BudgetSummary(
                                budget: trip.budget,
                                spent: budget.spentFor(trip.id),
                                compact: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                SectionTitle(title: 'All expenses · ${expenses.length}'),
                if (expenses.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No expenses yet. Open a trip to add one.'),
                    ),
                  )
                else
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: <Widget>[
                        for (final Expense e in expenses)
                          ExpenseTile(
                            expense: e,
                            tripName: tripById[e.tripId]!.name,
                            onTap: () => context.push(
                              '/trips/${e.tripId}/expenses/${e.id}',
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
