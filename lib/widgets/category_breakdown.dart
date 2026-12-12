import 'package:material_ui/material_ui.dart';

import '../models/expense.dart';
import '../utils/formatters.dart';

class CategoryBreakdown extends StatelessWidget {
  const CategoryBreakdown({super.key, required this.totals});

  final Map<ExpenseCategory, double> totals;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final double sum = totals.values.fold(0, (double a, double b) => a + b);
    final List<MapEntry<ExpenseCategory, double>> rows = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      children: <Widget>[
        for (final MapEntry<ExpenseCategory, double> row in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: <Widget>[
                Icon(row.key.icon, size: 20, color: row.key.color),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(child: Text(row.key.label)),
                          Text(
                            Formatters.money(row.value),
                            style: theme.textTheme.titleSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: sum == 0 ? 0 : row.value / sum,
                          minHeight: 6,
                          color: row.key.color,
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHigh,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
