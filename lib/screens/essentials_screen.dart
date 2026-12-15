import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/load_status.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';
import '../utils/trip_actions.dart';
import '../widgets/product_card.dart';
import '../widgets/state_views.dart';

class EssentialsScreen extends StatefulWidget {
  const EssentialsScreen({super.key});

  @override
  State<EssentialsScreen> createState() => _EssentialsScreenState();
}

class _EssentialsScreenState extends State<EssentialsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ProductProvider>().loadProducts();
    });
  }

  Future<void> _onRefresh() async {
    final String? error = await context.read<ProductProvider>().refresh();
    if (error != null && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Refresh failed: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProductProvider provider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel essentials'),
        leading: BackButton(onPressed: () => popOrGo(context, '/home')),
      ),
      body: switch (provider.status) {
        LoadStatus.initial ||
        LoadStatus.loading => const LoadingView(message: 'Loading products…'),
        LoadStatus.error => ErrorView(
          message: provider.errorMessage ?? 'Could not load products.',
          onRetry: () =>
              context.read<ProductProvider>().loadProducts(force: true),
        ),
        LoadStatus.success => _ProductGrid(
          provider: provider,
          onRefresh: _onRefresh,
        ),
      },
    );
  }
}

class _ProductGrid extends StatelessWidget {
  const _ProductGrid({required this.provider, required this.onRefresh});

  final ProductProvider provider;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final List<Product> products = provider.products;
    final double textScale = MediaQuery.textScalerOf(context).scale(1);

    return Column(
      children: <Widget>[
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('All'),
                  selected: provider.selectedCategory == null,
                  onSelected: (_) =>
                      context.read<ProductProvider>().selectCategory(null),
                ),
              ),
              ...provider.categories.map((String c) {
                final String label = Product.labelFor(c);
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: provider.selectedCategory == c,
                    onSelected: (_) =>
                        context.read<ProductProvider>().selectCategory(c),
                  ),
                );
              }),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: GridView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 150 + 70 * textScale,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final Product p = products[index];
                return ProductCard(
                  product: p,
                  onTap: () => context.push('/store/product/${p.id}'),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
