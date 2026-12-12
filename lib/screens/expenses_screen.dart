import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/expense.dart';
import '../models/trip.dart';
import '../providers/budget_provider.dart';
import '../providers/trip_provider.dart';
import '../widgets/budget_summary.dart';
import '../widgets/empty_state.dart';
import '../widgets/expense_tile.dart';
import 'not_found_screen.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key, required this.tripId});

  final int tripId;

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  ExpenseCategory? _filter;

  @override
  Widget build(BuildContext context) {
    final Trip? trip = context.watch<TripProvider>().byId(widget.tripId);
    if (trip == null) {
      return const NotFoundScreen(message: 'This trip does not exist.');
    }
    final BudgetProvider budget = context.watch<BudgetProvider>();
    final List<Expense> expenses = budget.forTrip(trip.id, category: _filter);

    return Scaffold(
      appBar: AppBar(title: Text('Expenses · ${trip.name}')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'addExpense',
        onPressed: () => context.push('/trips/${trip.id}/expenses/new'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add expense'),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: BudgetSummary(
                  budget: trip.budget,
                  spent: budget.spentFor(trip.id),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('All'),
                    selected: _filter == null,
                    onSelected: (_) => setState(() => _filter = null),
                  ),
                ),
                for (final ExpenseCategory c in ExpenseCategory.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: Icon(c.icon, size: 18),
                      label: Text(c.label),
                      selected: _filter == c,
                      onSelected: (_) =>
                          setState(() => _filter = _filter == c ? null : c),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: expenses.isEmpty
                ? EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: _filter == null
                        ? 'No expenses yet'
                        : 'No ${_filter!.label.toLowerCase()} expenses',
                    message: 'Add flights, hotels, food and other costs.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: expenses.length,
                    itemBuilder: (context, index) {
                      final Expense expense = expenses[index];
                      return Dismissible(
                        key: ValueKey<int>(expense.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          color: Theme.of(context).colorScheme.errorContainer,
                          child: const Icon(Icons.delete_outline_rounded),
                        ),
                        onDismissed: (_) => context
                            .read<BudgetProvider>()
                            .deleteExpense(expense.id),
                        child: ExpenseTile(
                          expense: expense,
                          onTap: () => context.push(
                            '/trips/${trip.id}/expenses/${expense.id}',
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
