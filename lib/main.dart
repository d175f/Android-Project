import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/json_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final JsonStorageService storage = JsonStorageService();
  final InitialData initialData = await loadInitialData(storage);

  runApp(TripPlannerApp(initialData: initialData, storage: storage));
}
