// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Stockora';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get rangeAll => 'All time';

  @override
  String get rangeLast7Days => 'Last 7 days';

  @override
  String get rangeThisMonth => 'This month';

  @override
  String get rangeCustom => 'Custom range…';

  @override
  String get rangeTitle => 'Show';

  @override
  String get unitPcs => 'pcs';

  @override
  String get unitSets => 'sets';

  @override
  String get unitDozen => 'dozen';

  @override
  String get unitKg => 'kg';

  @override
  String get unitPieceName => 'Piece';

  @override
  String get unitSetName => 'Set';

  @override
  String get unitDozenName => 'Dozen';

  @override
  String get unitKgName => 'Kilogram';

  @override
  String get reasonDamaged => 'Damaged';

  @override
  String get reasonLost => 'Lost / missing';

  @override
  String get reasonReturn => 'Customer return';

  @override
  String get reasonCount => 'Count correction';

  @override
  String get reasonOther => 'Other';

  @override
  String get tabStock => 'Stock';

  @override
  String get tabPurchase => 'Purchase';

  @override
  String get tabSale => 'Sale';

  @override
  String get tabReports => 'Reports';

  @override
  String get tabMore => 'More';

  @override
  String get addProduct => 'Add product';

  @override
  String get newPurchase => 'New purchase';

  @override
  String get newSale => 'New sale';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get save => 'Save';

  @override
  String get clear => 'Clear';

  @override
  String get ok => 'OK';

  @override
  String somethingWrong(Object error) {
    return 'Something went wrong: $error';
  }

  @override
  String get somethingWrongShort => 'Something went wrong.';

  @override
  String get dateLabel => 'Date';

  @override
  String get inactive => 'Inactive';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get lowStock => 'Low stock';

  @override
  String get notSet => 'Not set';

  @override
  String billNo(Object no) {
    return 'Bill $no';
  }

  @override
  String get errEnterQty => 'Enter a quantity.';

  @override
  String get errChooseReason => 'Please choose a reason.';

  @override
  String get errChooseProduct => 'Please choose a product.';

  @override
  String errWholeQty(Object product) {
    return 'Quantity of $product must be a whole number.';
  }

  @override
  String get errEnterCode => 'Please enter a product code.';

  @override
  String get errEnterProductName => 'Please enter the product name.';

  @override
  String get errOpeningNegative => 'Opening stock cannot be negative.';

  @override
  String errOpeningWhole(Object unit) {
    return 'Opening stock must be a whole number of $unit.';
  }

  @override
  String errCodeUsed(Object code, Object product) {
    return 'Code $code is already used by $product. Each product needs a unique code.';
  }

  @override
  String get errProductNotFound => 'Product not found.';

  @override
  String get errUnitLocked =>
      'The stock unit cannot be changed after purchases or sales are recorded.';

  @override
  String get errProductHasHistory =>
      'This product has purchase or sale history, so it cannot be deleted. Mark it inactive instead.';

  @override
  String get errAddItem => 'Add at least one item.';

  @override
  String get errChooseSupplier => 'Please choose a supplier.';

  @override
  String get errProductGone => 'A product in this entry no longer exists.';

  @override
  String errEnterQtyFor(Object product) {
    return 'Enter a quantity for $product.';
  }

  @override
  String errEnterWeightFor(Object product) {
    return 'Enter the weight in kg for $product.';
  }

  @override
  String errPriceNegative(Object product) {
    return 'Price of $product cannot be negative.';
  }

  @override
  String get errPurchaseNotFound => 'Purchase not found.';

  @override
  String errPurchaseDeleteSold(Object detail) {
    return 'This purchase can\'t be deleted because some of its stock was already sold. $detail';
  }

  @override
  String errAddedTwice(Object product) {
    return '$product is added twice. Combine it into one item.';
  }

  @override
  String get errSaleNotFound => 'Sale not found.';

  @override
  String get errEnterShopName => 'Please enter the shop name.';

  @override
  String errNotEnoughStock(Object date, Object product, Object qty) {
    return 'Not enough stock of $product on $date. Stock would go to $qty.';
  }

  @override
  String get errEnterSupplierName => 'Please enter the supplier name.';

  @override
  String errSupplierExists(Object name) {
    return 'A supplier named \"$name\" already exists.';
  }

  @override
  String get errSupplierHasPurchases =>
      'This supplier has purchases recorded, so it cannot be deleted. Mark it inactive instead.';

  @override
  String get chooseProduct => 'Choose product';

  @override
  String get addNewProduct => 'Add new product';

  @override
  String addNewProductNamed(Object name) {
    return 'Add new product \"$name\"';
  }

  @override
  String get noMatchingProduct => 'No matching product';

  @override
  String get added => 'Added';

  @override
  String get searchCodeOrName => 'Search by code or name';

  @override
  String get chooseSupplier => 'Choose supplier';

  @override
  String get searchSupplier => 'Search supplier';

  @override
  String get addNewSupplier => 'Add new supplier';

  @override
  String addNewSupplierNamed(Object name) {
    return 'Add new supplier \"$name\"';
  }

  @override
  String get noMatchingSupplier => 'No matching supplier';

  @override
  String get showInactiveProducts => 'Show inactive products';

  @override
  String get todaysSales => 'Today\'s sales';

  @override
  String billCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '1 bill',
    );
    return '$_temp0';
  }

  @override
  String get salesThisMonth => 'Sales this month';

  @override
  String get boughtThisMonth => 'Bought this month';

  @override
  String get allItems => 'All items';

  @override
  String noProductMatches(Object query) {
    return 'No product matches \"$query\"';
  }

  @override
  String get tryAnotherCodeOrName => 'Try another code or name.';

  @override
  String get nothingHere => 'Nothing here';

  @override
  String get allProductsEnoughStock => 'All products have enough stock.';

  @override
  String get noProductsYet => 'No products yet';

  @override
  String get noProductsYetHint => 'Tap \"Add product\" to add your first item.';

  @override
  String get perPiece => 'per piece';

  @override
  String get perSet => 'per set';

  @override
  String get perDozen => 'per dozen';

  @override
  String get perKg => 'per kg';

  @override
  String get enterNumberEg => 'Enter a number, e.g. 2.5';

  @override
  String get enterWholeNumber => 'Enter a whole number';

  @override
  String alreadyUsedBy(Object product) {
    return 'Already used by $product';
  }

  @override
  String get productUpdated => 'Product updated';

  @override
  String nameAdded(Object name) {
    return '$name added';
  }

  @override
  String get saveChanges => 'Save changes';

  @override
  String get editProduct => 'Edit product';

  @override
  String get product => 'Product';

  @override
  String get productCodeRequired => 'Product code *';

  @override
  String get productCodeHint => 'e.g. TB-01';

  @override
  String get productCodeHelper => 'Must be unique for every product';

  @override
  String get pleaseEnterCode => 'Please enter a product code';

  @override
  String get productNameRequired => 'Product name *';

  @override
  String get productNameHint => 'e.g. Tiffin Box';

  @override
  String get pleaseEnterProductName => 'Please enter the product name';

  @override
  String get sizeVariant => 'Size / variant';

  @override
  String get sizeHint => 'e.g. 3 tier';

  @override
  String get countStockIn => 'Count stock in';

  @override
  String get unitLockedHint =>
      'Unit can\'t be changed after purchases or sales are recorded.';

  @override
  String get openingStock => 'Opening stock';

  @override
  String get alreadyInShop => 'Already in shop';

  @override
  String get lowStockAlert => 'Low stock alert';

  @override
  String get optional => 'Optional';

  @override
  String get warnAtOrBelow => 'Warn at or below';

  @override
  String get price => 'Price';

  @override
  String get sellingPrice => 'Selling price';

  @override
  String get sellingPriceHelper =>
      'Filled in automatically when you make a sale';

  @override
  String get enterValidAmount => 'Enter a valid amount';

  @override
  String get category => 'Category';

  @override
  String get categoryHint => 'e.g. Tiffin';

  @override
  String get unitOnePiece => 'piece';

  @override
  String get unitOneSet => 'set';

  @override
  String get unitOneDozen => 'dozen';

  @override
  String get productNotFound => 'Product not found';

  @override
  String markedInactive(Object name) {
    return '$name marked inactive';
  }

  @override
  String activeAgain(Object name) {
    return '$name is active again';
  }

  @override
  String get deleteProductQ => 'Delete product?';

  @override
  String willBeRemoved(Object name) {
    return '$name will be removed.';
  }

  @override
  String get productDeleted => 'Product deleted';

  @override
  String get adjustStock => 'Adjust stock';

  @override
  String get markInactive => 'Mark inactive';

  @override
  String get markActive => 'Mark active';

  @override
  String get inStock => 'In stock';

  @override
  String get stockValue => 'Stock value';

  @override
  String get buyingSelling => 'Buying & selling';

  @override
  String get averageCost => 'Average cost';

  @override
  String get notBoughtYet => 'Not bought yet';

  @override
  String get lastBought => 'Last bought';

  @override
  String marginPer(Object amount, Object per) {
    return 'Margin $amount $per';
  }

  @override
  String get totalBought => 'Total bought';

  @override
  String get totalSold => 'Total sold';

  @override
  String lastSale(Object date) {
    return 'last sale: $date';
  }

  @override
  String atQty(Object qty) {
    return 'At $qty';
  }

  @override
  String get purchasePriceTrend => 'Purchase price trend';

  @override
  String historyCount(Object count) {
    return 'History ($count)';
  }

  @override
  String get noHistoryYet =>
      'No purchases or sales yet. They will be listed here with dates.';

  @override
  String boughtFrom(Object name) {
    return 'Bought from $name';
  }

  @override
  String get sold => 'Sold';

  @override
  String soldTo(Object name) {
    return 'Sold to $name';
  }

  @override
  String adjustedReason(Object reason) {
    return 'Adjusted: $reason';
  }

  @override
  String stockAfter(Object qty) {
    return 'Stock $qty';
  }

  @override
  String get purchases => 'Purchases';

  @override
  String get purchase => 'Purchase';

  @override
  String purchaseCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count purchases',
      one: '1 purchase',
    );
    return '$_temp0';
  }

  @override
  String get noPurchases => 'No purchases';

  @override
  String get noPurchasesHint => 'Purchases you record will show up here.';

  @override
  String totalAmount(Object amount) {
    return 'Total $amount';
  }

  @override
  String get total => 'Total';

  @override
  String itemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get deletePurchaseQ => 'Delete purchase?';

  @override
  String get deletePurchaseMsg =>
      'Stock added by this purchase will be removed again.';

  @override
  String get purchaseDeleted => 'Purchase deleted';

  @override
  String get notes => 'Notes';

  @override
  String get purchaseUpdated => 'Purchase updated';

  @override
  String purchaseSaved(Object items) {
    return 'Purchase saved · stock updated for $items';
  }

  @override
  String get editPurchase => 'Edit purchase';

  @override
  String get supplierRequired => 'Supplier *';

  @override
  String get supplierBillNo => 'Supplier bill no.';

  @override
  String get items => 'Items';

  @override
  String get noItemsPurchaseHint =>
      'No items yet. Tap \"Add item\" to choose what you bought.';

  @override
  String get addItem => 'Add item';

  @override
  String get savePurchase => 'Save purchase';

  @override
  String get remove => 'Remove';

  @override
  String lastBoughtAt(Object per, Object price) {
    return 'Last bought at $price $per';
  }

  @override
  String inStockQty(Object qty) {
    return 'In stock $qty';
  }

  @override
  String get qtyBoughtRequired => 'Quantity bought *';

  @override
  String get mustBeMoreThanZero => 'Must be more than 0';

  @override
  String get priceIs => 'Price is';

  @override
  String get perKgByWeight => 'Per kg (by weight)';

  @override
  String get totalWeightRequired => 'Total weight *';

  @override
  String get totalWeightHelper => 'Weight of all pieces together';

  @override
  String get enterWeightEg => 'Enter the weight, e.g. 4.5';

  @override
  String get rateRequired => 'Rate *';

  @override
  String get enterRate => 'Enter the rate';

  @override
  String get totalCost => 'Total cost';

  @override
  String get editedByYou => 'Edited by you';

  @override
  String get calculatedAuto => 'Calculated automatically; you can round it';

  @override
  String get recalculate => 'Recalculate';

  @override
  String get addToPurchase => 'Add to purchase';

  @override
  String get updateItem => 'Update item';

  @override
  String get sales => 'Sales';

  @override
  String billsWord(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'bills',
      one: 'bill',
    );
    return '$_temp0';
  }

  @override
  String get noSalesInPeriod => 'No sales in this period';

  @override
  String get noSalesHint => 'Tap \"New sale\" when you sell something.';

  @override
  String saleNo(Object id) {
    return 'Sale #$id';
  }

  @override
  String get deleteSaleQ => 'Delete sale?';

  @override
  String get deleteSaleMsg =>
      'The items in this sale will be added back to stock.';

  @override
  String get saleDeleted => 'Sale deleted · stock restored';

  @override
  String get walkInCustomer => 'Walk-in customer';

  @override
  String get billTotal => 'Bill total';

  @override
  String get whatWasSold => 'What was sold?';

  @override
  String get saleUpdated => 'Sale updated';

  @override
  String saleSaved(Object amount) {
    return 'Sale saved · $amount';
  }

  @override
  String get editSale => 'Edit sale';

  @override
  String get itemsSold => 'Items sold';

  @override
  String get noItemsSaleHint =>
      'No items yet. Tap \"Add item\" to choose what was sold.';

  @override
  String get addCustomerDetails => 'Add customer details (optional)';

  @override
  String get customerOptional => 'Customer (optional)';

  @override
  String get customerName => 'Customer name';

  @override
  String get customerPhone => 'Customer phone';

  @override
  String get billNoLabel => 'Bill no.';

  @override
  String get saveSale => 'Save sale';

  @override
  String get available => 'Available';

  @override
  String get qtySoldRequired => 'Quantity sold *';

  @override
  String onlyInStock(Object qty) {
    return 'Only $qty in stock';
  }

  @override
  String get sellingPriceRequired => 'Selling price *';

  @override
  String get enterPrice => 'Enter the price';

  @override
  String get amount => 'Amount';

  @override
  String get editedDiscount => 'Edited by you (discount / rounding)';

  @override
  String get changeForDiscount => 'Change it to give a discount';

  @override
  String get addToSale => 'Add to sale';

  @override
  String get deleteAdjustmentQ => 'Delete adjustment?';

  @override
  String deleteAdjustmentMsg(Object product) {
    return 'Stock of $product will be changed back.';
  }

  @override
  String get adjustmentDeleted => 'Adjustment deleted';

  @override
  String get stockAdjustments => 'Stock adjustments';

  @override
  String get noAdjustments => 'No adjustments';

  @override
  String get noAdjustmentsHint =>
      'Use this for damaged, lost or returned items, or to correct a count.';

  @override
  String get stockAdjusted => 'Stock adjusted';

  @override
  String get saveAdjustment => 'Save adjustment';

  @override
  String get productRequired => 'Product *';

  @override
  String currentStock(Object qty) {
    return 'Current stock: $qty';
  }

  @override
  String get removeStock => 'Remove stock';

  @override
  String get addStock => 'Add stock';

  @override
  String get qtyRequired => 'Quantity *';

  @override
  String get reasonRequired => 'Reason *';

  @override
  String get suppliers => 'Suppliers';

  @override
  String get supplier => 'Supplier';

  @override
  String get showInactiveSuppliers => 'Show inactive suppliers';

  @override
  String get addSupplier => 'Add supplier';

  @override
  String get searchNameOrPhone => 'Search by name or phone';

  @override
  String get noSuppliersYet => 'No suppliers yet';

  @override
  String get noSuppliersHint => 'Add the shops and wholesalers you buy from.';

  @override
  String get noPurchasesYet => 'No purchases yet';

  @override
  String lastOn(Object date) {
    return 'last $date';
  }

  @override
  String get deleteSupplierQ => 'Delete supplier?';

  @override
  String get supplierDeleted => 'Supplier deleted';

  @override
  String get supplierNotFound => 'Supplier not found';

  @override
  String get supplierUpdated => 'Supplier updated';

  @override
  String get editSupplier => 'Edit supplier';

  @override
  String get supplierNameRequired => 'Supplier name *';

  @override
  String get phone => 'Phone';

  @override
  String get address => 'Address';

  @override
  String get shopDetailsSaved => 'Shop details saved';

  @override
  String get startUsingApp => 'Start using the app';

  @override
  String get shopDetails => 'Shop details';

  @override
  String get welcome => 'Welcome!';

  @override
  String get welcomeHint =>
      'Let\'s set up your shop. You can change these details later.';

  @override
  String get shopNameRequired => 'Shop name *';

  @override
  String get ownerName => 'Owner name';

  @override
  String get gstNumber => 'GST number';

  @override
  String get language => 'Language';

  @override
  String get languageHint =>
      'Changes the app\'s buttons and labels. Names you type stay as typed.';

  @override
  String get shop => 'Shop';

  @override
  String get manage => 'Manage';

  @override
  String get suppliersHint => 'People and shops you buy from';

  @override
  String get adjustmentsHint => 'Damaged, lost, returned or recounted';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get salesOverTime => 'Sales over time';

  @override
  String get topSelling => 'Top selling';

  @override
  String notSoldInDays(Object days) {
    return 'Not sold in $days days';
  }

  @override
  String get purchasesBySupplier => 'Purchases by supplier';

  @override
  String get profit => 'Profit';

  @override
  String excludesNoCost(Object amount) {
    return 'Excludes $amount with no cost';
  }

  @override
  String percentOfSales(Object percent) {
    return '$percent% of sales';
  }

  @override
  String get salesMinusCost => 'Sales minus cost';

  @override
  String get stockValueNow => 'Stock value now';

  @override
  String itemsWithNoCost(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items with no cost',
      one: '1 item with no cost',
    );
    return '$_temp0';
  }

  @override
  String get atAverageCost => 'At average cost';

  @override
  String get perMonth => 'Per month';

  @override
  String get perDay => 'Per day';

  @override
  String get nothingSoldInPeriod => 'Nothing sold in this period';

  @override
  String qtySold(Object qty) {
    return '$qty sold';
  }

  @override
  String get allProductsReport => 'All products: bought, sold, profit';

  @override
  String daysCount(Object days) {
    return '$days days';
  }

  @override
  String everythingSold(Object days) {
    return 'Every product in stock sold at least once in the last $days days.';
  }

  @override
  String seeAll(Object count) {
    return 'See all $count';
  }

  @override
  String get noPurchasesInPeriod => 'No purchases in this period';

  @override
  String get tapChartHint => 'Tap the chart to see values';

  @override
  String get bought => 'Bought';

  @override
  String get productReport => 'Product report';

  @override
  String sortBy(Object by) {
    return 'Sort: $by';
  }

  @override
  String get noCost => 'No cost';

  @override
  String get loss => 'Loss';

  @override
  String get neverSold => 'Never sold';

  @override
  String lastSoldAgo(Object date, Object days) {
    return 'Last sold $date ($days days ago)';
  }

  @override
  String get inStockLower => 'in stock';

  @override
  String get errNotABackup => 'This file is not a Stockora backup.';

  @override
  String get errBackupTooNew =>
      'This backup was made by a newer version of the app. Update the app first.';

  @override
  String get errBackupDamaged =>
      'This backup file is damaged. Nothing was changed.';

  @override
  String get backupRestore => 'Backup & restore';

  @override
  String get backupRestoreHint => 'Keep a copy of all your data safe';

  @override
  String get saveBackup => 'Save a backup';

  @override
  String get saveBackupHint =>
      'Saves all products, suppliers, purchases and sales in one file. Keep it in a folder on this phone (like Downloads), or send it to WhatsApp, Google Drive or email so it is safe even if this phone is lost.';

  @override
  String get saveBackupButton => 'Save to phone';

  @override
  String get shareBackupButton => 'Share (WhatsApp, Drive, email)';

  @override
  String get chooseBackupFolder => 'Choose where to save the backup';

  @override
  String get noBackupYet => 'No backup saved yet';

  @override
  String lastBackup(Object date) {
    return 'Last backup: $date';
  }

  @override
  String backupShareSubject(Object shop) {
    return '$shop backup';
  }

  @override
  String get backupSaved => 'Backup saved';

  @override
  String get restoreBackup => 'Restore from a backup';

  @override
  String get restoreBackupHint =>
      'Use this on a new phone, or to go back to a saved copy. All data on this phone is replaced by the backup.';

  @override
  String get restoreBackupButton => 'Choose backup file';

  @override
  String get chooseBackupFile => 'Choose a Stockora backup';

  @override
  String get restoreQ => 'Restore this backup?';

  @override
  String backupFrom(Object date, Object shop) {
    return '$shop, saved on $date.';
  }

  @override
  String backupContents(Object products, Object purchases, Object sales) {
    return '$products products, $purchases purchases, $sales sales.';
  }

  @override
  String get restoreReplaces => 'All data now on this phone will be replaced.';

  @override
  String get restoreButton => 'Restore';

  @override
  String get restoreDone => 'Backup restored';

  @override
  String get restoreOnNewPhone => 'New phone? Restore from a backup';

  @override
  String get reportSummary => 'Summary';

  @override
  String get reportPeriod => 'Period';

  @override
  String get reportCreated => 'Created on';

  @override
  String reportCreatedOn(Object date) {
    return 'Created on $date';
  }

  @override
  String get billsLabel => 'Bills';

  @override
  String get salesWithNoCost => 'Sales with no cost (not in profit)';

  @override
  String get purchaseBills => 'Purchase bills';

  @override
  String get reportProducts => 'Products';

  @override
  String get reportStockNow => 'Stock now';

  @override
  String get colCode => 'Code';

  @override
  String get colUnit => 'Unit';

  @override
  String get colBoughtQty => 'Bought qty';

  @override
  String get colBoughtValue => 'Bought ₹';

  @override
  String get colSoldQty => 'Sold qty';

  @override
  String get colSalesValue => 'Sales ₹';

  @override
  String get colSaleNo => 'Sale #';

  @override
  String get colQty => 'Qty';

  @override
  String get colRate => 'Rate';

  @override
  String get colRatePer => 'Rate per';

  @override
  String get colWeightKg => 'Weight (kg)';

  @override
  String pageOf(Object page, Object total) {
    return 'Page $page of $total';
  }

  @override
  String billNoValue(Object no) {
    return 'Bill no. $no';
  }

  @override
  String get customer => 'Customer';

  @override
  String get item => 'Item';

  @override
  String get billThanks => 'Thank you! Please visit again.';

  @override
  String get export => 'Export';

  @override
  String get exportReport => 'Export this report';

  @override
  String get exportExcel => 'Excel sheet (.xlsx)';

  @override
  String get exportExcelHint =>
      'Products, sales, purchases and stock, ready to sort and total';

  @override
  String get exportPdf => 'PDF';

  @override
  String get exportPdfHint =>
      'Summary and product table, ready to print or send';

  @override
  String get preparing => 'Preparing…';

  @override
  String get bill => 'Bill';

  @override
  String get printBill => 'Print bill';

  @override
  String get printBillHint => 'Choose a printer, or save as PDF';

  @override
  String get shareBill => 'Send bill';

  @override
  String get shareBillHint => 'WhatsApp, email and more';

  @override
  String get printOrSendBill => 'Print or send bill';

  @override
  String get security => 'Security';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockOnHint => 'On: a PIN is needed to open the app';

  @override
  String get appLockOffHint => 'Off: anyone with this phone can open the app';

  @override
  String get lockWithPin => 'Lock the app with a PIN';

  @override
  String get lockWithPinHint =>
      'The app asks for the PIN when it opens, and again after it has been in the background for a minute.';

  @override
  String get changePin => 'Change PIN';

  @override
  String get unlockWithFingerprint => 'Unlock with fingerprint';

  @override
  String get fingerprintHint => 'Uses the fingerprints saved on this phone.';

  @override
  String get fingerprintNotSetUp => 'Fingerprint is not set up on this phone.';

  @override
  String get forgotPinHint =>
      'Forgot your PIN? Tap \"Forgot PIN\" on the lock screen and open the app with this phone\'s own screen lock.';

  @override
  String get forgotPin => 'Forgot PIN';

  @override
  String get enterPin => 'Enter PIN';

  @override
  String get enterCurrentPin => 'Enter your current PIN';

  @override
  String get chooseNewPin => 'Choose a 4-digit PIN';

  @override
  String get confirmNewPin => 'Enter the same PIN again';

  @override
  String get pinMismatch => 'The PINs did not match. Try again.';

  @override
  String get wrongPin => 'Wrong PIN. Try again.';

  @override
  String tooManyTries(Object seconds) {
    return 'Too many wrong tries. Wait $seconds seconds.';
  }

  @override
  String get unlockReason => 'Unlock the app';

  @override
  String get appLockTurnedOn => 'App lock is on';

  @override
  String get appLockTurnedOff => 'App lock is off';

  @override
  String get pinChanged => 'PIN changed';

  @override
  String get useFingerprint => 'Use fingerprint';

  @override
  String get eraseDigit => 'Erase';

  @override
  String get phoneLockNotSetUp =>
      'This phone has no screen lock set up, so the PIN cannot be skipped.';

  @override
  String get itemNumber => 'Number';

  @override
  String get itemNumberHint => 'e.g. 12';

  @override
  String get itemNumberHelper =>
      'Your shop\'s own number for this item (optional)';

  @override
  String get itemNumberSaleHelper =>
      'Saved on the product and printed on the bill';

  @override
  String itemNoValue(Object number) {
    return 'No. $number';
  }

  @override
  String get colItemNo => 'No.';

  @override
  String get purchasePrice => 'Purchase price';

  @override
  String purchaseRateValue(Object per, Object price) {
    return '$price $per';
  }

  @override
  String purchaseCostEach(Object per, Object price) {
    return 'That is $price $per';
  }

  @override
  String boughtOnDate(Object date) {
    return 'Bought on $date';
  }

  @override
  String get shopNameTamil => 'Shop name in Tamil';

  @override
  String get shopNameTamilHelper =>
      'Optional. Printed below the shop name on bills';

  @override
  String get costPriceHelper =>
      'What you paid for one. Shown when you make a sale, until you record a purchase';

  @override
  String get costFromProduct => 'Price entered on the product';
}
