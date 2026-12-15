import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/load_status.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';
import '../services/api_exception.dart';
import '../utils/trip_actions.dart';
import '../utils/formatters.dart';
import '../widgets/app_network_image.dart';
import '../widgets/common.dart';
import '../widgets/state_views.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final int? productId;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  LoadStatus _status = LoadStatus.loading;
  Product? _product;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.productId == null) {
      _status = LoadStatus.error;
      _error = 'This product link is not valid.';
    } else {
      _fetch();
    }
  }

  void _retry() {
    if (widget.productId == null) return;
    setState(() {
      _status = LoadStatus.loading;
      _error = null;
    });
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      final Product product = await context
          .read<ProductProvider>()
          .fetchProduct(widget.productId!);
      if (!mounted) return;
      setState(() {
        _product = product;
        _status = LoadStatus.success;
      });
    } on ApiException catch (e) {
      _fail(e.message);
    } catch (_) {
      _fail('Could not load this product.');
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _status = LoadStatus.error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) context.go('/home');
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Travel essentials'),
          leading: BackButton(onPressed: () => popOrGo(context, '/home')),
        ),
        body: switch (_status) {
          LoadStatus.initial || LoadStatus.loading => const LoadingView(),
          LoadStatus.error => ErrorView(
            message: _error ?? 'Something went wrong.',
            onRetry: _retry,
          ),
          LoadStatus.success => _ProductBody(product: _product!),
        },
      ),
    );
  }
}

class _ProductBody extends StatefulWidget {
  const _ProductBody({required this.product});

  final Product product;

  @override
  State<_ProductBody> createState() => _ProductBodyState();
}

class _ProductBodyState extends State<_ProductBody> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final Product p = widget.product;
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final List<String> images = p.images.isEmpty
        ? <String>[p.thumbnail]
        : p.images;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: <Widget>[
        Container(
          height: 280,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Stack(
            children: <Widget>[
              PageView.builder(
                itemCount: images.length,
                onPageChanged: (int i) => setState(() => _page = i),
                itemBuilder: (context, index) {
                  final Widget image = Padding(
                    padding: const EdgeInsets.all(24),
                    child: AppNetworkImage(
                      url: images[index],
                      fit: BoxFit.contain,
                      cacheWidth: 700,
                    ),
                  );
                  return index == 0
                      ? Hero(tag: 'product-${p.id}', child: image)
                      : image;
                },
              ),
              if (images.length > 1)
                Positioned(
                  bottom: 12,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List<Widget>.generate(images.length, (int i) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: i == _page ? 18 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: i == _page
                              ? colors.primary
                              : colors.onSurfaceVariant.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          '${p.categoryLabel} · ${p.brand}',
          style: text.labelLarge?.copyWith(color: colors.primary),
        ),
        const SizedBox(height: 6),
        Text(p.title, style: text.headlineSmall),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(
              Formatters.money(p.priceKzt),
              style: text.headlineSmall?.copyWith(color: colors.primary),
            ),
            RatingBadge(rating: p.rating),
            Text(
              p.stock > 0 ? 'In stock: ${p.stock}' : 'Out of stock',
              style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text('Description', style: text.titleMedium),
        const SizedBox(height: 8),
        Text(
          p.description,
          style: TextStyle(color: colors.onSurfaceVariant, height: 1.5),
        ),
        const SizedBox(height: 20),
        InfoPanel(
          child: Column(
            children: <Widget>[
              KeyValueRow(label: 'Product ID', value: '${p.id}'),
              KeyValueRow(label: 'Category', value: p.categoryLabel),
              KeyValueRow(
                label: 'Discount',
                value: '${p.discountPercentage.toStringAsFixed(1)}%',
              ),
              const KeyValueRow(label: 'Source', value: 'dummyjson.com'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Demo catalog: products are for display only.',
          textAlign: TextAlign.center,
          style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}
