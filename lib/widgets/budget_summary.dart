import 'package:material_ui/material_ui.dart';

import '../utils/app_colors.dart';
import '../utils/formatters.dart';

class BudgetSummary extends StatelessWidget {
  const BudgetSummary({
    super.key,
    required this.budget,
    required this.spent,
    this.compact = false,
  });

  final double budget;
  final double spent;
  final bool compact;

  double get remaining => budget - spent;

  double get progress {
    if (budget <= 0) return spent > 0 ? 1 : 0;
    return (spent / budget).clamp(0, 1).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final bool over = remaining < 0;
    final Color barColor = over ? AppColors.terracotta : colors.primary;

    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              color: barColor,
              backgroundColor: colors.surfaceContainerHigh,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${Formatters.money(spent)} of '
            '${Formatters.money(budget)} spent',
            style: theme.textTheme.bodySmall,
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            key: const Key('budgetProgress'),
            value: progress,
            minHeight: 10,
            color: barColor,
            backgroundColor: colors.surfaceContainerHigh,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 24,
          runSpacing: 8,
          children: <Widget>[
            _Figure(label: 'Total budget', value: Formatters.money(budget)),
            _Figure(label: 'Total spent', value: Formatters.money(spent)),
            _Figure(
              key: const Key('remainingFigure'),
              label: over ? 'Over budget' : 'Remaining',
              value: Formatters.money(remaining.abs()),
              color: over ? AppColors.terracotta : colors.primary,
            ),
          ],
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    super.key,
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
