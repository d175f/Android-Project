import 'package:material_ui/material_ui.dart';

import '../widgets/empty_state.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      body: const EmptyState(
        icon: Icons.luggage_outlined,
        title: 'My Trips',
        message: 'Coming soon.',
      ),
    );
  }
}
