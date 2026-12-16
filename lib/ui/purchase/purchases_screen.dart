import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../widgets/pickers.dart';
import 'purchase_list.dart';

/// Purchase tab: history of stock bought, with a button to record a new one.
class PurchasesScreen extends StatefulWidget {
  const PurchasesScreen({super.key});

  @override
  State<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends State<PurchasesScreen> {
  DateRange _range = DateRange.thisMonth();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Purchases')),
      body: PurchaseList(
        range: _range,
        header: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: DateRangeChip(value: _range, onChanged: (r) => setState(() => _range = r)),
          ),
        ),
      ),
    );
  }
}
