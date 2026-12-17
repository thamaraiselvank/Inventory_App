import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../l10n/l10n.dart';
import '../state/app_store.dart';
import 'more/more_screen.dart';
import 'purchase/purchase_form_screen.dart';
import 'purchase/purchases_screen.dart';
import 'reports/reports_screen.dart';
import 'sale/sale_form_screen.dart';
import 'sale/sales_screen.dart';
import 'stock/product_form_screen.dart';
import 'stock/stock_screen.dart';

/// Main screen with bottom navigation tabs.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _tabs = <Widget>[
    StockScreen(),
    PurchasesScreen(),
    SalesScreen(),
    ReportsScreen(),
    MoreScreen(),
  ];

  /// The main action button for the current tab. It lives here (not in the
  /// tab screens) so that snack bars push it up instead of covering it.
  Widget? _fab() {
    final l = context.l10n;
    final (String label, Widget Function() screen)? action = switch (_index) {
      0 => (l.addProduct, () => const ProductFormScreen()),
      1 => (l.newPurchase, () => const PurchaseFormScreen()),
      2 => (l.newSale, () => const SaleFormScreen()),
      _ => null,
    };
    if (action == null) return null;
    return FloatingActionButton.extended(
      key: ValueKey(_index),
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => action.$2()),
      ),
      icon: const Icon(Icons.add),
      label: Text(action.$1),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      floatingActionButton: _fab(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const _StockIcon(Icons.inventory_2_outlined),
            selectedIcon: const _StockIcon(Icons.inventory_2),
            label: l.tabStock,
          ),
          NavigationDestination(
            icon: const Icon(Icons.add_shopping_cart_outlined),
            selectedIcon: const Icon(Icons.add_shopping_cart),
            label: l.tabPurchase,
          ),
          NavigationDestination(
            icon: const Icon(Icons.point_of_sale_outlined),
            selectedIcon: const Icon(Icons.point_of_sale),
            label: l.tabSale,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            selectedIcon: const Icon(Icons.insights),
            label: l.tabReports,
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu),
            selectedIcon: const Icon(Icons.menu_open),
            label: l.tabMore,
          ),
        ],
      ),
    );
  }
}

/// Stock tab icon with a badge counting low and out-of-stock products.
class _StockIcon extends StatefulWidget {
  const _StockIcon(this.icon);

  final IconData icon;

  @override
  State<_StockIcon> createState() => _StockIconState();
}

class _StockIconState extends State<_StockIcon> {
  int? _revision;
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    if (store.revision != _revision) {
      _revision = store.revision;
      store.products.counts().then((c) {
        if (mounted && c.low + c.out != _count) {
          setState(() => _count = c.low + c.out);
        }
      });
    }
    return Badge(
      isLabelVisible: _count > 0,
      label: Text('$_count'),
      backgroundColor: StockColors.low(Theme.of(context).colorScheme),
      // Dark-mode orange is light, so it needs dark text to stay readable.
      textColor: Theme.of(context).brightness == Brightness.dark
          ? Colors.black
          : Colors.white,
      child: Icon(widget.icon),
    );
  }
}
