/// Plain data classes mapped to/from database rows.
library;

String? _blankToNull(String? s) {
  if (s == null) return null;
  final t = s.trim();
  return t.isEmpty ? null : t;
}

/// How a product's stock is counted.
enum StockUnit {
  piece('piece', 'Piece', 'pcs', false),
  set('set', 'Set', 'sets', false),
  dozen('dozen', 'Dozen', 'dozen', false),
  kg('kg', 'Kilogram', 'kg', true);

  const StockUnit(this.key, this.label, this.short, this.allowsDecimal);

  final String key;
  final String label;
  final String short;
  final bool allowsDecimal;

  static StockUnit fromKey(String key) =>
      StockUnit.values.firstWhere((u) => u.key == key, orElse: () => StockUnit.piece);
}

/// Whether a purchase rate is per stock unit (piece/set/...) or per kg.
enum PriceBasis {
  unit('unit'),
  kg('kg');

  const PriceBasis(this.key);
  final String key;

  static PriceBasis fromKey(String key) => key == 'kg' ? PriceBasis.kg : PriceBasis.unit;
}

class Shop {
  const Shop({
    required this.name,
    this.nameTa,
    this.ownerName,
    this.phone,
    this.address,
    this.gstNo,
  });

  /// May hold line breaks: the owner can split a long name over lines.
  final String name;

  /// The shop name in Tamil, optional. Printed below [name] on bills.
  final String? nameTa;
  final String? ownerName;
  final String? phone;
  final String? address;
  final String? gstNo;

  /// [name] on one line, for titles and message subjects.
  String get oneLineName => name.trim().replaceAll(RegExp(r'\s*\n\s*'), ' ');

  factory Shop.fromRow(Map<String, Object?> r) => Shop(
        name: r['name'] as String,
        nameTa: r['name_ta'] as String?,
        ownerName: r['owner_name'] as String?,
        phone: r['phone'] as String?,
        address: r['address'] as String?,
        gstNo: r['gst_no'] as String?,
      );

  Map<String, Object?> toRow() => {
        'name': name.trim(),
        'name_ta': _blankToNull(nameTa),
        'owner_name': _blankToNull(ownerName),
        'phone': _blankToNull(phone),
        'address': _blankToNull(address),
        'gst_no': _blankToNull(gstNo),
      };
}

class Product {
  const Product({
    this.id,
    required this.code,
    required this.name,
    this.itemNo,
    this.size,
    this.category,
    this.unit = StockUnit.piece,
    this.openingMilli = 0,
    this.sellingPricePaise,
    this.costPricePaise,
    this.lowStockMilli,
    this.active = true,
    this.stockMilli = 0,
  });

  final int? id;
  final String code;
  final String name;

  /// The shop's own number for this item (optional, not unique). Printed on bills.
  final String? itemNo;
  final String? size;
  final String? category;
  final StockUnit unit;
  final int openingMilli;
  final int? sellingPricePaise;

  /// Purchase price of one stock unit typed on the product (optional).
  /// Shown on the sale screen until a purchase is recorded; not used for
  /// profit, which comes from recorded purchases only.
  final int? costPricePaise;
  final int? lowStockMilli;
  final bool active;

  /// Current stock, calculated from transactions (read-only).
  final int stockMilli;

  static String normalizeCode(String code) => code.trim().toUpperCase();

  /// "Tiffin Box (3 tier)" or just "Tiffin Box".
  String get displayName =>
      (size == null || size!.isEmpty) ? name : '$name ($size)';

  bool get isOut => stockMilli <= 0;

  bool get isLow =>
      !isOut && lowStockMilli != null && stockMilli <= lowStockMilli!;

  factory Product.fromRow(Map<String, Object?> r) => Product(
        id: r['id'] as int,
        code: r['code'] as String,
        name: r['name'] as String,
        itemNo: r['item_no'] as String?,
        size: r['size'] as String?,
        category: r['category'] as String?,
        unit: StockUnit.fromKey(r['unit'] as String),
        openingMilli: r['opening_milli'] as int,
        sellingPricePaise: r['selling_price_paise'] as int?,
        costPricePaise: r['cost_price_paise'] as int?,
        lowStockMilli: r['low_stock_milli'] as int?,
        active: (r['active'] as int) == 1,
        stockMilli: (r['stock_milli'] as int?) ?? (r['opening_milli'] as int),
      );

  Map<String, Object?> toRow() => {
        'code': code.trim(),
        'code_norm': normalizeCode(code),
        'name': name.trim(),
        'name_norm': name.trim().toLowerCase(),
        'item_no': _blankToNull(itemNo),
        'size': _blankToNull(size),
        'category': _blankToNull(category),
        'unit': unit.key,
        'opening_milli': openingMilli,
        'selling_price_paise': sellingPricePaise,
        'cost_price_paise': costPricePaise,
        'low_stock_milli': lowStockMilli,
        'active': active ? 1 : 0,
      };
}

class Supplier {
  const Supplier({
    this.id,
    required this.name,
    this.phone,
    this.address,
    this.notes,
    this.active = true,
  });

  final int? id;
  final String name;
  final String? phone;
  final String? address;
  final String? notes;
  final bool active;

  static String normalizeName(String name) =>
      name.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

  factory Supplier.fromRow(Map<String, Object?> r) => Supplier(
        id: r['id'] as int,
        name: r['name'] as String,
        phone: r['phone'] as String?,
        address: r['address'] as String?,
        notes: r['notes'] as String?,
        active: (r['active'] as int) == 1,
      );

  Map<String, Object?> toRow() => {
        'name': name.trim(),
        'name_norm': normalizeName(name),
        'phone': _blankToNull(phone),
        'address': _blankToNull(address),
        'notes': _blankToNull(notes),
        'active': active ? 1 : 0,
      };
}

class PurchaseLine {
  const PurchaseLine({
    this.id,
    required this.productId,
    required this.qtyMilli,
    this.priceBasis = PriceBasis.unit,
    this.weightMilli,
    required this.ratePaise,
    required this.totalPaise,
    this.productName,
    this.productCode,
    this.productUnit,
  });

  final int? id;
  final int productId;
  final int qtyMilli;
  final PriceBasis priceBasis;
  final int? weightMilli;
  final int ratePaise;
  final int totalPaise;

  // Joined product info, for display only.
  final String? productName;
  final String? productCode;
  final StockUnit? productUnit;

  /// Cost of one stock unit (paise), used later for profit.
  int get costPerUnitPaise =>
      qtyMilli == 0 ? 0 : (totalPaise * 1000 / qtyMilli).round();

  factory PurchaseLine.fromRow(Map<String, Object?> r) => PurchaseLine(
        id: r['id'] as int,
        productId: r['product_id'] as int,
        qtyMilli: r['qty_milli'] as int,
        priceBasis: PriceBasis.fromKey(r['price_basis'] as String),
        weightMilli: r['weight_milli'] as int?,
        ratePaise: r['rate_paise'] as int,
        totalPaise: r['total_paise'] as int,
        productName: r['product_name'] as String?,
        productCode: r['product_code'] as String?,
        productUnit: r['product_unit'] == null
            ? null
            : StockUnit.fromKey(r['product_unit'] as String),
      );

  Map<String, Object?> toRow(int purchaseId) => {
        'purchase_id': purchaseId,
        'product_id': productId,
        'qty_milli': qtyMilli,
        'price_basis': priceBasis.key,
        'weight_milli': priceBasis == PriceBasis.kg ? weightMilli : null,
        'rate_paise': ratePaise,
        'total_paise': totalPaise,
      };
}

class Purchase {
  const Purchase({
    this.id,
    required this.date,
    required this.supplierId,
    this.billNo,
    this.notes,
    this.lines = const [],
    this.supplierName,
  });

  final int? id;
  final String date;
  final int supplierId;
  final String? billNo;
  final String? notes;
  final List<PurchaseLine> lines;
  final String? supplierName;

  int get totalPaise => lines.fold(0, (s, l) => s + l.totalPaise);

  Map<String, Object?> toRow() => {
        'date': date,
        'supplier_id': supplierId,
        'bill_no': _blankToNull(billNo),
        'notes': _blankToNull(notes),
      };
}

/// One row of the purchase history list.
class PurchaseSummary {
  const PurchaseSummary({
    required this.id,
    required this.date,
    required this.supplierName,
    required this.itemCount,
    required this.totalPaise,
    required this.itemsPreview,
    this.billNo,
  });

  final int id;
  final String date;
  final String supplierName;
  final int itemCount;
  final int totalPaise;
  final String itemsPreview;
  final String? billNo;
}

class SaleLine {
  const SaleLine({
    this.id,
    required this.productId,
    required this.qtyMilli,
    required this.ratePaise,
    required this.totalPaise,
    this.productName,
    this.productCode,
    this.productItemNo,
    this.productUnit,
  });

  final int? id;
  final int productId;
  final int qtyMilli;
  final int ratePaise;
  final int totalPaise;

  final String? productName;
  final String? productCode;
  final String? productItemNo;
  final StockUnit? productUnit;

  factory SaleLine.fromRow(Map<String, Object?> r) => SaleLine(
        id: r['id'] as int,
        productId: r['product_id'] as int,
        qtyMilli: r['qty_milli'] as int,
        ratePaise: r['rate_paise'] as int,
        totalPaise: r['total_paise'] as int,
        productName: r['product_name'] as String?,
        productCode: r['product_code'] as String?,
        productItemNo: r['product_item_no'] as String?,
        productUnit: r['product_unit'] == null
            ? null
            : StockUnit.fromKey(r['product_unit'] as String),
      );

  Map<String, Object?> toRow(int saleId) => {
        'sale_id': saleId,
        'product_id': productId,
        'qty_milli': qtyMilli,
        'rate_paise': ratePaise,
        'total_paise': totalPaise,
      };
}

class Sale {
  const Sale({
    this.id,
    required this.date,
    this.customerName,
    this.customerPhone,
    this.billNo,
    this.notes,
    this.lines = const [],
  });

  final int? id;
  final String date;
  final String? customerName;
  final String? customerPhone;
  final String? billNo;
  final String? notes;
  final List<SaleLine> lines;

  int get totalPaise => lines.fold(0, (s, l) => s + l.totalPaise);

  Map<String, Object?> toRow() => {
        'date': date,
        'customer_name': _blankToNull(customerName),
        'customer_phone': _blankToNull(customerPhone),
        'bill_no': _blankToNull(billNo),
        'notes': _blankToNull(notes),
      };
}

class SaleSummary {
  const SaleSummary({
    required this.id,
    required this.date,
    required this.itemCount,
    required this.totalPaise,
    required this.itemsPreview,
    this.customerName,
    this.billNo,
  });

  final int id;
  final String date;
  final int itemCount;
  final int totalPaise;
  final String itemsPreview;
  final String? customerName;
  final String? billNo;
}

class Adjustment {
  const Adjustment({
    this.id,
    required this.date,
    required this.productId,
    required this.qtyMilli,
    required this.reason,
    this.notes,
    this.productName,
    this.productCode,
    this.productUnit,
  });

  final int? id;
  final String date;
  final int productId;

  /// Positive adds stock, negative removes it.
  final int qtyMilli;
  final String reason;
  final String? notes;

  final String? productName;
  final String? productCode;
  final StockUnit? productUnit;

  static const reasons = ['Damaged', 'Lost / missing', 'Customer return', 'Count correction', 'Other'];

  factory Adjustment.fromRow(Map<String, Object?> r) => Adjustment(
        id: r['id'] as int,
        date: r['date'] as String,
        productId: r['product_id'] as int,
        qtyMilli: r['qty_milli'] as int,
        reason: r['reason'] as String,
        notes: r['notes'] as String?,
        productName: r['product_name'] as String?,
        productCode: r['product_code'] as String?,
        productUnit: r['product_unit'] == null
            ? null
            : StockUnit.fromKey(r['product_unit'] as String),
      );

  Map<String, Object?> toRow() => {
        'date': date,
        'product_id': productId,
        'qty_milli': qtyMilli,
        'reason': reason.trim(),
        'notes': _blankToNull(notes),
      };
}
