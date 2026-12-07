import 'package:material_ui/material_ui.dart';

import '../widgets/empty_state.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Budget')),
      body: const EmptyState(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Budget',
        message: 'Coming soon.',
      ),
    );
  }
}
