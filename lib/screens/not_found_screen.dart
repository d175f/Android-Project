import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/empty_state.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, this.message = 'This page does not exist.'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: EmptyState(
        icon: Icons.travel_explore_rounded,
        title: 'Nothing here',
        message: message,
        action: FilledButton(
          onPressed: () => context.go('/home'),
          child: const Text('Back to Home'),
        ),
      ),
    );
  }
}
