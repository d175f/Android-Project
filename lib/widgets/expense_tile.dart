import 'package:material_ui/material_ui.dart';

import '../models/expense.dart';
import '../utils/formatters.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({
    super.key,
    required this.expense,
    required this.onTap,
    this.tripName,
  });

  final Expense expense;
  final VoidCallback onTap;
  final String? tripName;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<String> details = <String>[
      Formatters.date(expense.date),
      expense.category.label,
    ];
    if (tripName != null) details.insert(0, tripName!);
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: expense.category.color.withValues(alpha: 0.15),
        child: Icon(expense.category.icon, color: expense.category.color),
      ),
      title: Text(expense.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        details.join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        Formatters.money(expense.amount),
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
