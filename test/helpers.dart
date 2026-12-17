import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripplanner/app.dart';
import 'package:tripplanner/services/json_storage_service.dart';
import 'package:tripplanner/services/product_api_service.dart';

class MemoryStorage extends JsonStorageService {
  MemoryStorage([Map<String, Object>? files])
    : files = files ?? <String, Object>{};

  final Map<String, Object> files;

  @override
  Future<Object?> read(String fileName) async {
    final Object? value = files[fileName];
    return value == null ? null : jsonDecode(jsonEncode(value));
  }

  @override
  Future<void> write(String fileName, Object data) async {
    files[fileName] = jsonDecode(jsonEncode(data)) as Object;
  }

  @override
  Future<void> delete(String fileName) async => files.remove(fileName);
}

const String sunglassesJson =
    '{"id": 1, "title": "Classic Sunglasses", "price": 25, '
    '"category": "sunglasses", "rating": 4.4, "stock": 12, '
    '"brand": "Shade", "thumbnail": "", "images": []}';

const String chargerJson =
    '{"id": 12, "title": "Travel Charger", "price": 19.99, '
    '"category": "mobile-accessories", "rating": 3.9, "stock": 0, '
    '"thumbnail": "", "images": []}';

MockClient fakeApi({int status = 200, bool offline = false}) {
  return MockClient((http.Request request) async {
    if (offline) throw const SocketException('offline');
    if (status != 200) return http.Response('error', status);
    final String path = request.url.path;
    if (path == '/products/category/sunglasses') {
      return http.Response('{"products": [$sunglassesJson]}', 200);
    }
    if (path == '/products/category/mobile-accessories') {
      return http.Response(
        '{"products": [$chargerJson, $sunglassesJson]}',
        200,
      );
    }
    if (path.startsWith('/products/category/')) {
      return http.Response('{"products": []}', 200);
    }
    if (path == '/products/12') return http.Response(chargerJson, 200);
    return http.Response('{"message": "not found"}', 404);
  });
}

Map<String, dynamic> tripJson(
  int id, {
  String name = 'Roman holiday',
  int fromDays = 10,
  int toDays = 14,
  double budget = 100000,
}) {
  final DateTime t = DateTime.now();
  final DateTime today = DateTime(t.year, t.month, t.day);
  return <String, dynamic>{
    'id': id,
    'name': name,
    'destination': 'Rome, Italy',
    'startDate': today.add(Duration(days: fromDays)).toIso8601String(),
    'endDate': today.add(Duration(days: toDays)).toIso8601String(),
    'budget': budget,
  };
}

Future<Widget> buildTestApp({
  MemoryStorage? storage,
  String initialLocation = '/home',
  http.Client? client,
}) async {
  FlutterSecureStorage.setMockInitialValues(<String, String>{});
  final MemoryStorage files = storage ?? MemoryStorage();
  final InitialData data = await loadInitialData(files);
  return TripPlannerApp(
    initialData: data,
    storage: files,
    initialLocation: initialLocation,
    productApi: ProductApiService(client: client ?? fakeApi()),
  );
}

void usePhoneScreen(WidgetTester tester, {Size size = const Size(390, 844)}) {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}
