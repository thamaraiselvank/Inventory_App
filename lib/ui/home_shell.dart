import 'package:material_ui/material_ui.dart';

import 'more/more_screen.dart';
import 'purchase/purchase_form_screen.dart';
import 'purchase/purchases_screen.dart';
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
    MoreScreen(),
  ];

  /// The main action button for the current tab. It lives here (not in the
  /// tab screens) so that snack bars push it up instead of covering it.
  Widget? _fab() {
    final (String label, Widget Function() screen)? action = switch (_index) {
      0 => ('Add product', () => const ProductFormScreen()),
      1 => ('New purchase', () => const PurchaseFormScreen()),
      2 => ('New sale', () => const SaleFormScreen()),
      _ => null,
    };
    if (action == null) return null;
    return FloatingActionButton.extended(
      key: ValueKey(action.$1),
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => action.$2())),
      icon: const Icon(Icons.add),
      label: Text(action.$1),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      floatingActionButton: _fab(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Stock',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_shopping_cart_outlined),
            selectedIcon: Icon(Icons.add_shopping_cart),
            label: 'Purchase',
          ),
          NavigationDestination(
            icon: Icon(Icons.point_of_sale_outlined),
            selectedIcon: Icon(Icons.point_of_sale),
            label: 'Sale',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu),
            selectedIcon: Icon(Icons.menu_open),
            label: 'More',
          ),
        ],
      ),
    );
  }
}
