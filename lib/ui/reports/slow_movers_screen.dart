import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/qty.dart';
import '../../data/report_repository.dart';
import '../stock/product_detail_screen.dart';

/// Full list of products in stock that have not sold recently.
class SlowMoversScreen extends StatelessWidget {
  const SlowMoversScreen({super.key, required this.items, required this.days});

  final List<SlowMover> items;
  final int days;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Not sold in $days days')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(children: [for (final m in items) SlowMoverTile(item: m)]),
          ),
        ],
      ),
    );
  }
}

class SlowMoverTile extends StatelessWidget {
  const SlowMoverTile({super.key, required this.item});

  final SlowMover item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final p = item.product;
    return ListTile(
      title: Text(p.displayName, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        item.lastSoldDate == null
            ? '${p.code} · Never sold'
            : '${p.code} · Last sold ${Dates.friendly(item.lastSoldDate!)} (${item.daysSinceSale} days ago)',
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text('${Qty.format(p.stockMilli)} ${p.unit.short}', style: text.titleSmall),
          Text('in stock', style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
        ],
      ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: p.id!)),
      ),
    );
  }
}
