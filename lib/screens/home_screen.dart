import 'package:material_ui/material_ui.dart';

import '../widgets/empty_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: const EmptyState(
        icon: Icons.home_outlined,
        title: 'Home',
        message: 'Coming soon.',
      ),
    );
  }
}
