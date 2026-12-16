import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/money.dart';
import '../../core/qty.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';
import '../adjustments/adjustment_form_screen.dart';
import '../widgets/common.dart';
import '../widgets/loader.dart';
import 'product_form_screen.dart';
import 'stock_widgets.dart';

/// One product: current stock, details and actions.
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context) {
    final store = context.read<AppStore>();
    return Loader<Product?>(
      load: () => store.products.get(productId),
      builder: (context, product) {
        if (product == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(icon: Icons.inventory_2_outlined, title: 'Product not found'),
          );
        }
        return _ProductDetailView(product: product);
      },
    );
  }
}

class _ProductDetailView extends StatelessWidget {
  const _ProductDetailView({required this.product});

  final Product product;

  Future<void> _onMenu(BuildContext context, String action) async {
    final store = context.read<AppStore>();
    try {
      switch (action) {
        case 'adjust':
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AdjustmentFormScreen(product: product)),
          );
        case 'inactive':
          await store.write(() => store.products.setActive(product.id!, false));
          if (context.mounted) showMessage(context, '${product.name} marked inactive');
        case 'active':
          await store.write(() => store.products.setActive(product.id!, true));
          if (context.mounted) showMessage(context, '${product.name} is active again');
        case 'delete':
          final ok = await confirm(
            context,
            title: 'Delete product?',
            message: '${product.displayName} (${product.code}) will be removed.',
          );
          if (!ok) return;
          await store.write(() => store.products.delete(product.id!));
          if (context.mounted) {
            Navigator.pop(context);
            showMessage(context, 'Product deleted');
          }
      }
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final p = product;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProductFormScreen(product: p)),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (a) => _onMenu(context, a),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'adjust', child: Text('Adjust stock')),
              if (p.active)
                const PopupMenuItem(value: 'inactive', child: Text('Mark inactive'))
              else
                const PopupMenuItem(value: 'active', child: Text('Mark active')),
              const PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    children: [
                      Tag(p.code, color: scheme.primary),
                      if (!p.active) Tag('Inactive', color: scheme.outline),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(p.displayName, style: text.headlineSmall),
                  if (p.category != null) ...[
                    const SizedBox(height: 2),
                    Text(p.category!, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                  const SizedBox(height: 20),
                  Text('In stock', style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant)),
                  StockBadge(product: p, large: true),
                ],
              ),
            ),
          ),
          const SectionLabel('Details'),
          Card(
            child: Column(
              children: [
                _InfoRow(label: 'Stock unit', value: p.unit.label),
                _InfoRow(label: 'Opening stock', value: '${Qty.format(p.openingMilli)} ${p.unit.short}'),
                _InfoRow(
                  label: 'Selling price',
                  value: p.sellingPricePaise == null
                      ? 'Not set'
                      : '${Money.format(p.sellingPricePaise!)} / ${p.unit.key}',
                ),
                _InfoRow(
                  label: 'Low stock alert',
                  value: p.lowStockMilli == null
                      ? 'Not set'
                      : 'At ${Qty.format(p.lowStockMilli!)} ${p.unit.short}',
                  last: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.last = false});

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: last
            ? null
            : Border(bottom: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5))),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant))),
          Text(value, style: text.bodyLarge),
        ],
      ),
    );
  }
}
