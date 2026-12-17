import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tripplanner/models/load_status.dart';
import 'package:tripplanner/models/product.dart';
import 'package:tripplanner/providers/product_provider.dart';
import 'package:tripplanner/services/api_exception.dart';
import 'package:tripplanner/services/product_api_service.dart';

import 'helpers.dart';

Future<String> errorOf(Future<Object?> Function() call) async {
  try {
    await call();
  } on ApiException catch (e) {
    return e.message;
  }
  return 'no error';
}

void main() {
  test('travel products are loaded from every category once', () async {
    final List<Product> products = await ProductApiService(client: fakeApi())
        .fetchTravelProducts();
    expect(products.map((Product p) => p.id), <int>[1, 12]);
    expect(products.last.price, 19.99);
  });

  test('fetchProduct parses one product', () async {
    final Product product = await ProductApiService(client: fakeApi())
        .fetchProduct(12);
    expect(product.title, 'Travel Charger');
    expect(product.categoryLabel, 'Mobile Accessories');
  });

  test('errors: offline, server error, not found, invalid JSON', () async {
    expect(
      await errorOf(
        () =>
            ProductApiService(client: fakeApi(offline: true))
                .fetchTravelProducts(),
      ),
      contains('No internet connection'),
    );
    expect(
      await errorOf(
        () =>
            ProductApiService(client: fakeApi(status: 503))
                .fetchTravelProducts(),
      ),
      contains('server is having problems'),
    );
    expect(
      await errorOf(
        () => ProductApiService(client: fakeApi()).fetchProduct(999),
      ),
      'Item does not exist.',
    );
    final MockClient broken = MockClient(
      (_) async => http.Response('<html>', 200),
    );
    expect(
      await errorOf(
        () => ProductApiService(client: broken).fetchTravelProducts(),
      ),
      'The server sent unexpected data.',
    );
  });

  test('ProductProvider goes loading → error → success', () async {
    bool online = false;
    final MockClient store = fakeApi();
    final MockClient client = MockClient((http.Request request) async {
      if (!online) return http.Response('down', 503);
      return store.get(request.url);
    });
    final ProductProvider provider = ProductProvider(
      api: ProductApiService(client: client),
    );
    expect(provider.status, LoadStatus.initial);
    final Future<void> first = provider.loadProducts();
    expect(provider.status, LoadStatus.loading);
    await first;
    expect(provider.status, LoadStatus.error);
    expect(provider.errorMessage, isNotNull);

    online = true;
    await provider.loadProducts(force: true);
    expect(provider.status, LoadStatus.success);
    expect(provider.products.length, 2);

    provider.selectCategory('sunglasses');
    expect(provider.products.single.title, 'Classic Sunglasses');
    expect(provider.categories, <String>['mobile-accessories', 'sunglasses']);
  });
}
