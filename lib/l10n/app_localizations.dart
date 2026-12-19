import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ta'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Stockora'**
  String get appTitle;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @rangeAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get rangeAll;

  /// No description provided for @rangeLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get rangeLast7Days;

  /// No description provided for @rangeThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get rangeThisMonth;

  /// No description provided for @rangeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom range…'**
  String get rangeCustom;

  /// No description provided for @rangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get rangeTitle;

  /// No description provided for @unitPcs.
  ///
  /// In en, this message translates to:
  /// **'pcs'**
  String get unitPcs;

  /// No description provided for @unitSets.
  ///
  /// In en, this message translates to:
  /// **'sets'**
  String get unitSets;

  /// No description provided for @unitDozen.
  ///
  /// In en, this message translates to:
  /// **'dozen'**
  String get unitDozen;

  /// No description provided for @unitKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get unitKg;

  /// No description provided for @unitPieceName.
  ///
  /// In en, this message translates to:
  /// **'Piece'**
  String get unitPieceName;

  /// No description provided for @unitSetName.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get unitSetName;

  /// No description provided for @unitDozenName.
  ///
  /// In en, this message translates to:
  /// **'Dozen'**
  String get unitDozenName;

  /// No description provided for @unitKgName.
  ///
  /// In en, this message translates to:
  /// **'Kilogram'**
  String get unitKgName;

  /// No description provided for @reasonDamaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get reasonDamaged;

  /// No description provided for @reasonLost.
  ///
  /// In en, this message translates to:
  /// **'Lost / missing'**
  String get reasonLost;

  /// No description provided for @reasonReturn.
  ///
  /// In en, this message translates to:
  /// **'Customer return'**
  String get reasonReturn;

  /// No description provided for @reasonCount.
  ///
  /// In en, this message translates to:
  /// **'Count correction'**
  String get reasonCount;

  /// No description provided for @reasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reasonOther;

  /// No description provided for @tabStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get tabStock;

  /// No description provided for @tabPurchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get tabPurchase;

  /// No description provided for @tabSale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get tabSale;

  /// No description provided for @tabReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get tabReports;

  /// No description provided for @tabMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tabMore;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// No description provided for @newPurchase.
  ///
  /// In en, this message translates to:
  /// **'New purchase'**
  String get newPurchase;

  /// No description provided for @newSale.
  ///
  /// In en, this message translates to:
  /// **'New sale'**
  String get newSale;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @somethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {error}'**
  String somethingWrong(Object error);

  /// No description provided for @somethingWrongShort.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get somethingWrongShort;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// No description provided for @lowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get lowStock;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @billNo.
  ///
  /// In en, this message translates to:
  /// **'Bill {no}'**
  String billNo(Object no);

  /// No description provided for @errEnterQty.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity.'**
  String get errEnterQty;

  /// No description provided for @errChooseReason.
  ///
  /// In en, this message translates to:
  /// **'Please choose a reason.'**
  String get errChooseReason;

  /// No description provided for @errChooseProduct.
  ///
  /// In en, this message translates to:
  /// **'Please choose a product.'**
  String get errChooseProduct;

  /// No description provided for @errWholeQty.
  ///
  /// In en, this message translates to:
  /// **'Quantity of {product} must be a whole number.'**
  String errWholeQty(Object product);

  /// No description provided for @errEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter a product code.'**
  String get errEnterCode;

  /// No description provided for @errEnterProductName.
  ///
  /// In en, this message translates to:
  /// **'Please enter the product name.'**
  String get errEnterProductName;

  /// No description provided for @errOpeningNegative.
  ///
  /// In en, this message translates to:
  /// **'Opening stock cannot be negative.'**
  String get errOpeningNegative;

  /// No description provided for @errOpeningWhole.
  ///
  /// In en, this message translates to:
  /// **'Opening stock must be a whole number of {unit}.'**
  String errOpeningWhole(Object unit);

  /// No description provided for @errCodeUsed.
  ///
  /// In en, this message translates to:
  /// **'Code {code} is already used by {product}. Each product needs a unique code.'**
  String errCodeUsed(Object code, Object product);

  /// No description provided for @errProductNotFound.
  ///
  /// In en, this message translates to:
  /// **'Product not found.'**
  String get errProductNotFound;

  /// No description provided for @errUnitLocked.
  ///
  /// In en, this message translates to:
  /// **'The stock unit cannot be changed after purchases or sales are recorded.'**
  String get errUnitLocked;

  /// No description provided for @errProductHasHistory.
  ///
  /// In en, this message translates to:
  /// **'This product has purchase or sale history, so it cannot be deleted. Mark it inactive instead.'**
  String get errProductHasHistory;

  /// No description provided for @errAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add at least one item.'**
  String get errAddItem;

  /// No description provided for @errChooseSupplier.
  ///
  /// In en, this message translates to:
  /// **'Please choose a supplier.'**
  String get errChooseSupplier;

  /// No description provided for @errProductGone.
  ///
  /// In en, this message translates to:
  /// **'A product in this entry no longer exists.'**
  String get errProductGone;

  /// No description provided for @errEnterQtyFor.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity for {product}.'**
  String errEnterQtyFor(Object product);

  /// No description provided for @errEnterWeightFor.
  ///
  /// In en, this message translates to:
  /// **'Enter the weight in kg for {product}.'**
  String errEnterWeightFor(Object product);

  /// No description provided for @errPriceNegative.
  ///
  /// In en, this message translates to:
  /// **'Price of {product} cannot be negative.'**
  String errPriceNegative(Object product);

  /// No description provided for @errPurchaseNotFound.
  ///
  /// In en, this message translates to:
  /// **'Purchase not found.'**
  String get errPurchaseNotFound;

  /// No description provided for @errPurchaseDeleteSold.
  ///
  /// In en, this message translates to:
  /// **'This purchase can\'t be deleted because some of its stock was already sold. {detail}'**
  String errPurchaseDeleteSold(Object detail);

  /// No description provided for @errAddedTwice.
  ///
  /// In en, this message translates to:
  /// **'{product} is added twice. Combine it into one item.'**
  String errAddedTwice(Object product);

  /// No description provided for @errSaleNotFound.
  ///
  /// In en, this message translates to:
  /// **'Sale not found.'**
  String get errSaleNotFound;

  /// No description provided for @errEnterShopName.
  ///
  /// In en, this message translates to:
  /// **'Please enter the shop name.'**
  String get errEnterShopName;

  /// No description provided for @errNotEnoughStock.
  ///
  /// In en, this message translates to:
  /// **'Not enough stock of {product} on {date}. Stock would go to {qty}.'**
  String errNotEnoughStock(Object date, Object product, Object qty);

  /// No description provided for @errEnterSupplierName.
  ///
  /// In en, this message translates to:
  /// **'Please enter the supplier name.'**
  String get errEnterSupplierName;

  /// No description provided for @errSupplierExists.
  ///
  /// In en, this message translates to:
  /// **'A supplier named \"{name}\" already exists.'**
  String errSupplierExists(Object name);

  /// No description provided for @errSupplierHasPurchases.
  ///
  /// In en, this message translates to:
  /// **'This supplier has purchases recorded, so it cannot be deleted. Mark it inactive instead.'**
  String get errSupplierHasPurchases;

  /// No description provided for @chooseProduct.
  ///
  /// In en, this message translates to:
  /// **'Choose product'**
  String get chooseProduct;

  /// No description provided for @addNewProduct.
  ///
  /// In en, this message translates to:
  /// **'Add new product'**
  String get addNewProduct;

  /// No description provided for @addNewProductNamed.
  ///
  /// In en, this message translates to:
  /// **'Add new product \"{name}\"'**
  String addNewProductNamed(Object name);

  /// No description provided for @noMatchingProduct.
  ///
  /// In en, this message translates to:
  /// **'No matching product'**
  String get noMatchingProduct;

  /// No description provided for @added.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get added;

  /// No description provided for @searchCodeOrName.
  ///
  /// In en, this message translates to:
  /// **'Search by code or name'**
  String get searchCodeOrName;

  /// No description provided for @chooseSupplier.
  ///
  /// In en, this message translates to:
  /// **'Choose supplier'**
  String get chooseSupplier;

  /// No description provided for @searchSupplier.
  ///
  /// In en, this message translates to:
  /// **'Search supplier'**
  String get searchSupplier;

  /// No description provided for @addNewSupplier.
  ///
  /// In en, this message translates to:
  /// **'Add new supplier'**
  String get addNewSupplier;

  /// No description provided for @addNewSupplierNamed.
  ///
  /// In en, this message translates to:
  /// **'Add new supplier \"{name}\"'**
  String addNewSupplierNamed(Object name);

  /// No description provided for @noMatchingSupplier.
  ///
  /// In en, this message translates to:
  /// **'No matching supplier'**
  String get noMatchingSupplier;

  /// No description provided for @showInactiveProducts.
  ///
  /// In en, this message translates to:
  /// **'Show inactive products'**
  String get showInactiveProducts;

  /// No description provided for @todaysSales.
  ///
  /// In en, this message translates to:
  /// **'Today\'s sales'**
  String get todaysSales;

  /// No description provided for @billCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill} other{{count} bills}}'**
  String billCount(num count);

  /// No description provided for @salesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Sales this month'**
  String get salesThisMonth;

  /// No description provided for @boughtThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Bought this month'**
  String get boughtThisMonth;

  /// No description provided for @allItems.
  ///
  /// In en, this message translates to:
  /// **'All items'**
  String get allItems;

  /// No description provided for @noProductMatches.
  ///
  /// In en, this message translates to:
  /// **'No product matches \"{query}\"'**
  String noProductMatches(Object query);

  /// No description provided for @tryAnotherCodeOrName.
  ///
  /// In en, this message translates to:
  /// **'Try another code or name.'**
  String get tryAnotherCodeOrName;

  /// No description provided for @nothingHere.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get nothingHere;

  /// No description provided for @allProductsEnoughStock.
  ///
  /// In en, this message translates to:
  /// **'All products have enough stock.'**
  String get allProductsEnoughStock;

  /// No description provided for @noProductsYet.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get noProductsYet;

  /// No description provided for @noProductsYetHint.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Add product\" to add your first item.'**
  String get noProductsYetHint;

  /// No description provided for @perPiece.
  ///
  /// In en, this message translates to:
  /// **'per piece'**
  String get perPiece;

  /// No description provided for @perSet.
  ///
  /// In en, this message translates to:
  /// **'per set'**
  String get perSet;

  /// No description provided for @perDozen.
  ///
  /// In en, this message translates to:
  /// **'per dozen'**
  String get perDozen;

  /// No description provided for @perKg.
  ///
  /// In en, this message translates to:
  /// **'per kg'**
  String get perKg;

  /// No description provided for @enterNumberEg.
  ///
  /// In en, this message translates to:
  /// **'Enter a number, e.g. 2.5'**
  String get enterNumberEg;

  /// No description provided for @enterWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number'**
  String get enterWholeNumber;

  /// No description provided for @alreadyUsedBy.
  ///
  /// In en, this message translates to:
  /// **'Already used by {product}'**
  String alreadyUsedBy(Object product);

  /// No description provided for @productUpdated.
  ///
  /// In en, this message translates to:
  /// **'Product updated'**
  String get productUpdated;

  /// No description provided for @nameAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added'**
  String nameAdded(Object name);

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProduct;

  /// No description provided for @product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product;

  /// No description provided for @productCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Product code *'**
  String get productCodeRequired;

  /// No description provided for @productCodeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. TB-01'**
  String get productCodeHint;

  /// No description provided for @productCodeHelper.
  ///
  /// In en, this message translates to:
  /// **'Must be unique for every product'**
  String get productCodeHelper;

  /// No description provided for @pleaseEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter a product code'**
  String get pleaseEnterCode;

  /// No description provided for @productNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Product name *'**
  String get productNameRequired;

  /// No description provided for @productNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Tiffin Box'**
  String get productNameHint;

  /// No description provided for @pleaseEnterProductName.
  ///
  /// In en, this message translates to:
  /// **'Please enter the product name'**
  String get pleaseEnterProductName;

  /// No description provided for @sizeVariant.
  ///
  /// In en, this message translates to:
  /// **'Size / variant'**
  String get sizeVariant;

  /// No description provided for @sizeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 3 tier'**
  String get sizeHint;

  /// No description provided for @countStockIn.
  ///
  /// In en, this message translates to:
  /// **'Count stock in'**
  String get countStockIn;

  /// No description provided for @unitLockedHint.
  ///
  /// In en, this message translates to:
  /// **'Unit can\'t be changed after purchases or sales are recorded.'**
  String get unitLockedHint;

  /// No description provided for @openingStock.
  ///
  /// In en, this message translates to:
  /// **'Opening stock'**
  String get openingStock;

  /// No description provided for @alreadyInShop.
  ///
  /// In en, this message translates to:
  /// **'Already in shop'**
  String get alreadyInShop;

  /// No description provided for @lowStockAlert.
  ///
  /// In en, this message translates to:
  /// **'Low stock alert'**
  String get lowStockAlert;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @warnAtOrBelow.
  ///
  /// In en, this message translates to:
  /// **'Warn at or below'**
  String get warnAtOrBelow;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @sellingPrice.
  ///
  /// In en, this message translates to:
  /// **'Selling price'**
  String get sellingPrice;

  /// No description provided for @sellingPriceHelper.
  ///
  /// In en, this message translates to:
  /// **'Filled in automatically when you make a sale'**
  String get sellingPriceHelper;

  /// No description provided for @enterValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get enterValidAmount;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @categoryHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Tiffin'**
  String get categoryHint;

  /// No description provided for @unitOnePiece.
  ///
  /// In en, this message translates to:
  /// **'piece'**
  String get unitOnePiece;

  /// No description provided for @unitOneSet.
  ///
  /// In en, this message translates to:
  /// **'set'**
  String get unitOneSet;

  /// No description provided for @unitOneDozen.
  ///
  /// In en, this message translates to:
  /// **'dozen'**
  String get unitOneDozen;

  /// No description provided for @productNotFound.
  ///
  /// In en, this message translates to:
  /// **'Product not found'**
  String get productNotFound;

  /// No description provided for @markedInactive.
  ///
  /// In en, this message translates to:
  /// **'{name} marked inactive'**
  String markedInactive(Object name);

  /// No description provided for @activeAgain.
  ///
  /// In en, this message translates to:
  /// **'{name} is active again'**
  String activeAgain(Object name);

  /// No description provided for @deleteProductQ.
  ///
  /// In en, this message translates to:
  /// **'Delete product?'**
  String get deleteProductQ;

  /// No description provided for @willBeRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed.'**
  String willBeRemoved(Object name);

  /// No description provided for @productDeleted.
  ///
  /// In en, this message translates to:
  /// **'Product deleted'**
  String get productDeleted;

  /// No description provided for @adjustStock.
  ///
  /// In en, this message translates to:
  /// **'Adjust stock'**
  String get adjustStock;

  /// No description provided for @markInactive.
  ///
  /// In en, this message translates to:
  /// **'Mark inactive'**
  String get markInactive;

  /// No description provided for @markActive.
  ///
  /// In en, this message translates to:
  /// **'Mark active'**
  String get markActive;

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get inStock;

  /// No description provided for @stockValue.
  ///
  /// In en, this message translates to:
  /// **'Stock value'**
  String get stockValue;

  /// No description provided for @buyingSelling.
  ///
  /// In en, this message translates to:
  /// **'Buying & selling'**
  String get buyingSelling;

  /// No description provided for @averageCost.
  ///
  /// In en, this message translates to:
  /// **'Average cost'**
  String get averageCost;

  /// No description provided for @notBoughtYet.
  ///
  /// In en, this message translates to:
  /// **'Not bought yet'**
  String get notBoughtYet;

  /// No description provided for @lastBought.
  ///
  /// In en, this message translates to:
  /// **'Last bought'**
  String get lastBought;

  /// No description provided for @marginPer.
  ///
  /// In en, this message translates to:
  /// **'Margin {amount} {per}'**
  String marginPer(Object amount, Object per);

  /// No description provided for @totalBought.
  ///
  /// In en, this message translates to:
  /// **'Total bought'**
  String get totalBought;

  /// No description provided for @totalSold.
  ///
  /// In en, this message translates to:
  /// **'Total sold'**
  String get totalSold;

  /// No description provided for @lastSale.
  ///
  /// In en, this message translates to:
  /// **'last sale: {date}'**
  String lastSale(Object date);

  /// No description provided for @atQty.
  ///
  /// In en, this message translates to:
  /// **'At {qty}'**
  String atQty(Object qty);

  /// No description provided for @purchasePriceTrend.
  ///
  /// In en, this message translates to:
  /// **'Purchase price trend'**
  String get purchasePriceTrend;

  /// No description provided for @historyCount.
  ///
  /// In en, this message translates to:
  /// **'History ({count})'**
  String historyCount(Object count);

  /// No description provided for @noHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'No purchases or sales yet. They will be listed here with dates.'**
  String get noHistoryYet;

  /// No description provided for @boughtFrom.
  ///
  /// In en, this message translates to:
  /// **'Bought from {name}'**
  String boughtFrom(Object name);

  /// No description provided for @sold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get sold;

  /// No description provided for @soldTo.
  ///
  /// In en, this message translates to:
  /// **'Sold to {name}'**
  String soldTo(Object name);

  /// No description provided for @adjustedReason.
  ///
  /// In en, this message translates to:
  /// **'Adjusted: {reason}'**
  String adjustedReason(Object reason);

  /// No description provided for @stockAfter.
  ///
  /// In en, this message translates to:
  /// **'Stock {qty}'**
  String stockAfter(Object qty);

  /// No description provided for @purchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get purchases;

  /// No description provided for @purchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get purchase;

  /// No description provided for @purchaseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 purchase} other{{count} purchases}}'**
  String purchaseCount(num count);

  /// No description provided for @noPurchases.
  ///
  /// In en, this message translates to:
  /// **'No purchases'**
  String get noPurchases;

  /// No description provided for @noPurchasesHint.
  ///
  /// In en, this message translates to:
  /// **'Purchases you record will show up here.'**
  String get noPurchasesHint;

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total {amount}'**
  String totalAmount(Object amount);

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @itemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String itemCount(num count);

  /// No description provided for @deletePurchaseQ.
  ///
  /// In en, this message translates to:
  /// **'Delete purchase?'**
  String get deletePurchaseQ;

  /// No description provided for @deletePurchaseMsg.
  ///
  /// In en, this message translates to:
  /// **'Stock added by this purchase will be removed again.'**
  String get deletePurchaseMsg;

  /// No description provided for @purchaseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Purchase deleted'**
  String get purchaseDeleted;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @purchaseUpdated.
  ///
  /// In en, this message translates to:
  /// **'Purchase updated'**
  String get purchaseUpdated;

  /// No description provided for @purchaseSaved.
  ///
  /// In en, this message translates to:
  /// **'Purchase saved · stock updated for {items}'**
  String purchaseSaved(Object items);

  /// No description provided for @editPurchase.
  ///
  /// In en, this message translates to:
  /// **'Edit purchase'**
  String get editPurchase;

  /// No description provided for @supplierRequired.
  ///
  /// In en, this message translates to:
  /// **'Supplier *'**
  String get supplierRequired;

  /// No description provided for @supplierBillNo.
  ///
  /// In en, this message translates to:
  /// **'Supplier bill no.'**
  String get supplierBillNo;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items;

  /// No description provided for @noItemsPurchaseHint.
  ///
  /// In en, this message translates to:
  /// **'No items yet. Tap \"Add item\" to choose what you bought.'**
  String get noItemsPurchaseHint;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItem;

  /// No description provided for @savePurchase.
  ///
  /// In en, this message translates to:
  /// **'Save purchase'**
  String get savePurchase;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @lastBoughtAt.
  ///
  /// In en, this message translates to:
  /// **'Last bought at {price} {per}'**
  String lastBoughtAt(Object per, Object price);

  /// No description provided for @inStockQty.
  ///
  /// In en, this message translates to:
  /// **'In stock {qty}'**
  String inStockQty(Object qty);

  /// No description provided for @qtyBoughtRequired.
  ///
  /// In en, this message translates to:
  /// **'Quantity bought *'**
  String get qtyBoughtRequired;

  /// No description provided for @mustBeMoreThanZero.
  ///
  /// In en, this message translates to:
  /// **'Must be more than 0'**
  String get mustBeMoreThanZero;

  /// No description provided for @priceIs.
  ///
  /// In en, this message translates to:
  /// **'Price is'**
  String get priceIs;

  /// No description provided for @perKgByWeight.
  ///
  /// In en, this message translates to:
  /// **'Per kg (by weight)'**
  String get perKgByWeight;

  /// No description provided for @totalWeightRequired.
  ///
  /// In en, this message translates to:
  /// **'Total weight *'**
  String get totalWeightRequired;

  /// No description provided for @totalWeightHelper.
  ///
  /// In en, this message translates to:
  /// **'Weight of all pieces together'**
  String get totalWeightHelper;

  /// No description provided for @enterWeightEg.
  ///
  /// In en, this message translates to:
  /// **'Enter the weight, e.g. 4.5'**
  String get enterWeightEg;

  /// No description provided for @rateRequired.
  ///
  /// In en, this message translates to:
  /// **'Rate *'**
  String get rateRequired;

  /// No description provided for @enterRate.
  ///
  /// In en, this message translates to:
  /// **'Enter the rate'**
  String get enterRate;

  /// No description provided for @totalCost.
  ///
  /// In en, this message translates to:
  /// **'Total cost'**
  String get totalCost;

  /// No description provided for @editedByYou.
  ///
  /// In en, this message translates to:
  /// **'Edited by you'**
  String get editedByYou;

  /// No description provided for @calculatedAuto.
  ///
  /// In en, this message translates to:
  /// **'Calculated automatically; you can round it'**
  String get calculatedAuto;

  /// No description provided for @recalculate.
  ///
  /// In en, this message translates to:
  /// **'Recalculate'**
  String get recalculate;

  /// No description provided for @addToPurchase.
  ///
  /// In en, this message translates to:
  /// **'Add to purchase'**
  String get addToPurchase;

  /// No description provided for @updateItem.
  ///
  /// In en, this message translates to:
  /// **'Update item'**
  String get updateItem;

  /// No description provided for @sales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get sales;

  /// No description provided for @billsWord.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{bill} other{bills}}'**
  String billsWord(num count);

  /// No description provided for @noSalesInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No sales in this period'**
  String get noSalesInPeriod;

  /// No description provided for @noSalesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap \"New sale\" when you sell something.'**
  String get noSalesHint;

  /// No description provided for @saleNo.
  ///
  /// In en, this message translates to:
  /// **'Sale #{id}'**
  String saleNo(Object id);

  /// No description provided for @deleteSaleQ.
  ///
  /// In en, this message translates to:
  /// **'Delete sale?'**
  String get deleteSaleQ;

  /// No description provided for @deleteSaleMsg.
  ///
  /// In en, this message translates to:
  /// **'The items in this sale will be added back to stock.'**
  String get deleteSaleMsg;

  /// No description provided for @saleDeleted.
  ///
  /// In en, this message translates to:
  /// **'Sale deleted · stock restored'**
  String get saleDeleted;

  /// No description provided for @walkInCustomer.
  ///
  /// In en, this message translates to:
  /// **'Walk-in customer'**
  String get walkInCustomer;

  /// No description provided for @billTotal.
  ///
  /// In en, this message translates to:
  /// **'Bill total'**
  String get billTotal;

  /// No description provided for @whatWasSold.
  ///
  /// In en, this message translates to:
  /// **'What was sold?'**
  String get whatWasSold;

  /// No description provided for @saleUpdated.
  ///
  /// In en, this message translates to:
  /// **'Sale updated'**
  String get saleUpdated;

  /// No description provided for @saleSaved.
  ///
  /// In en, this message translates to:
  /// **'Sale saved · {amount}'**
  String saleSaved(Object amount);

  /// No description provided for @editSale.
  ///
  /// In en, this message translates to:
  /// **'Edit sale'**
  String get editSale;

  /// No description provided for @itemsSold.
  ///
  /// In en, this message translates to:
  /// **'Items sold'**
  String get itemsSold;

  /// No description provided for @noItemsSaleHint.
  ///
  /// In en, this message translates to:
  /// **'No items yet. Tap \"Add item\" to choose what was sold.'**
  String get noItemsSaleHint;

  /// No description provided for @addCustomerDetails.
  ///
  /// In en, this message translates to:
  /// **'Add customer details (optional)'**
  String get addCustomerDetails;

  /// No description provided for @customerOptional.
  ///
  /// In en, this message translates to:
  /// **'Customer (optional)'**
  String get customerOptional;

  /// No description provided for @customerName.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get customerName;

  /// No description provided for @customerPhone.
  ///
  /// In en, this message translates to:
  /// **'Customer phone'**
  String get customerPhone;

  /// No description provided for @billNoLabel.
  ///
  /// In en, this message translates to:
  /// **'Bill no.'**
  String get billNoLabel;

  /// No description provided for @saveSale.
  ///
  /// In en, this message translates to:
  /// **'Save sale'**
  String get saveSale;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @qtySoldRequired.
  ///
  /// In en, this message translates to:
  /// **'Quantity sold *'**
  String get qtySoldRequired;

  /// No description provided for @onlyInStock.
  ///
  /// In en, this message translates to:
  /// **'Only {qty} in stock'**
  String onlyInStock(Object qty);

  /// No description provided for @sellingPriceRequired.
  ///
  /// In en, this message translates to:
  /// **'Selling price *'**
  String get sellingPriceRequired;

  /// No description provided for @enterPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter the price'**
  String get enterPrice;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @editedDiscount.
  ///
  /// In en, this message translates to:
  /// **'Edited by you (discount / rounding)'**
  String get editedDiscount;

  /// No description provided for @changeForDiscount.
  ///
  /// In en, this message translates to:
  /// **'Change it to give a discount'**
  String get changeForDiscount;

  /// No description provided for @addToSale.
  ///
  /// In en, this message translates to:
  /// **'Add to sale'**
  String get addToSale;

  /// No description provided for @deleteAdjustmentQ.
  ///
  /// In en, this message translates to:
  /// **'Delete adjustment?'**
  String get deleteAdjustmentQ;

  /// No description provided for @deleteAdjustmentMsg.
  ///
  /// In en, this message translates to:
  /// **'Stock of {product} will be changed back.'**
  String deleteAdjustmentMsg(Object product);

  /// No description provided for @adjustmentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Adjustment deleted'**
  String get adjustmentDeleted;

  /// No description provided for @stockAdjustments.
  ///
  /// In en, this message translates to:
  /// **'Stock adjustments'**
  String get stockAdjustments;

  /// No description provided for @noAdjustments.
  ///
  /// In en, this message translates to:
  /// **'No adjustments'**
  String get noAdjustments;

  /// No description provided for @noAdjustmentsHint.
  ///
  /// In en, this message translates to:
  /// **'Use this for damaged, lost or returned items, or to correct a count.'**
  String get noAdjustmentsHint;

  /// No description provided for @stockAdjusted.
  ///
  /// In en, this message translates to:
  /// **'Stock adjusted'**
  String get stockAdjusted;

  /// No description provided for @saveAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Save adjustment'**
  String get saveAdjustment;

  /// No description provided for @productRequired.
  ///
  /// In en, this message translates to:
  /// **'Product *'**
  String get productRequired;

  /// No description provided for @currentStock.
  ///
  /// In en, this message translates to:
  /// **'Current stock: {qty}'**
  String currentStock(Object qty);

  /// No description provided for @removeStock.
  ///
  /// In en, this message translates to:
  /// **'Remove stock'**
  String get removeStock;

  /// No description provided for @addStock.
  ///
  /// In en, this message translates to:
  /// **'Add stock'**
  String get addStock;

  /// No description provided for @qtyRequired.
  ///
  /// In en, this message translates to:
  /// **'Quantity *'**
  String get qtyRequired;

  /// No description provided for @reasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Reason *'**
  String get reasonRequired;

  /// No description provided for @suppliers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get suppliers;

  /// No description provided for @supplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplier;

  /// No description provided for @showInactiveSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Show inactive suppliers'**
  String get showInactiveSuppliers;

  /// No description provided for @addSupplier.
  ///
  /// In en, this message translates to:
  /// **'Add supplier'**
  String get addSupplier;

  /// No description provided for @searchNameOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Search by name or phone'**
  String get searchNameOrPhone;

  /// No description provided for @noSuppliersYet.
  ///
  /// In en, this message translates to:
  /// **'No suppliers yet'**
  String get noSuppliersYet;

  /// No description provided for @noSuppliersHint.
  ///
  /// In en, this message translates to:
  /// **'Add the shops and wholesalers you buy from.'**
  String get noSuppliersHint;

  /// No description provided for @noPurchasesYet.
  ///
  /// In en, this message translates to:
  /// **'No purchases yet'**
  String get noPurchasesYet;

  /// No description provided for @lastOn.
  ///
  /// In en, this message translates to:
  /// **'last {date}'**
  String lastOn(Object date);

  /// No description provided for @deleteSupplierQ.
  ///
  /// In en, this message translates to:
  /// **'Delete supplier?'**
  String get deleteSupplierQ;

  /// No description provided for @supplierDeleted.
  ///
  /// In en, this message translates to:
  /// **'Supplier deleted'**
  String get supplierDeleted;

  /// No description provided for @supplierNotFound.
  ///
  /// In en, this message translates to:
  /// **'Supplier not found'**
  String get supplierNotFound;

  /// No description provided for @supplierUpdated.
  ///
  /// In en, this message translates to:
  /// **'Supplier updated'**
  String get supplierUpdated;

  /// No description provided for @editSupplier.
  ///
  /// In en, this message translates to:
  /// **'Edit supplier'**
  String get editSupplier;

  /// No description provided for @supplierNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Supplier name *'**
  String get supplierNameRequired;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @shopDetailsSaved.
  ///
  /// In en, this message translates to:
  /// **'Shop details saved'**
  String get shopDetailsSaved;

  /// No description provided for @startUsingApp.
  ///
  /// In en, this message translates to:
  /// **'Start using the app'**
  String get startUsingApp;

  /// No description provided for @shopDetails.
  ///
  /// In en, this message translates to:
  /// **'Shop details'**
  String get shopDetails;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get welcome;

  /// No description provided for @welcomeHint.
  ///
  /// In en, this message translates to:
  /// **'Let\'s set up your shop. You can change these details later.'**
  String get welcomeHint;

  /// No description provided for @shopNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Shop name *'**
  String get shopNameRequired;

  /// No description provided for @ownerName.
  ///
  /// In en, this message translates to:
  /// **'Owner name'**
  String get ownerName;

  /// No description provided for @gstNumber.
  ///
  /// In en, this message translates to:
  /// **'GST number'**
  String get gstNumber;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageHint.
  ///
  /// In en, this message translates to:
  /// **'Changes the app\'s buttons and labels. Names you type stay as typed.'**
  String get languageHint;

  /// No description provided for @shop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shop;

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @suppliersHint.
  ///
  /// In en, this message translates to:
  /// **'People and shops you buy from'**
  String get suppliersHint;

  /// No description provided for @adjustmentsHint.
  ///
  /// In en, this message translates to:
  /// **'Damaged, lost, returned or recounted'**
  String get adjustmentsHint;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @salesOverTime.
  ///
  /// In en, this message translates to:
  /// **'Sales over time'**
  String get salesOverTime;

  /// No description provided for @topSelling.
  ///
  /// In en, this message translates to:
  /// **'Top selling'**
  String get topSelling;

  /// No description provided for @notSoldInDays.
  ///
  /// In en, this message translates to:
  /// **'Not sold in {days} days'**
  String notSoldInDays(Object days);

  /// No description provided for @purchasesBySupplier.
  ///
  /// In en, this message translates to:
  /// **'Purchases by supplier'**
  String get purchasesBySupplier;

  /// No description provided for @profit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get profit;

  /// No description provided for @excludesNoCost.
  ///
  /// In en, this message translates to:
  /// **'Excludes {amount} with no cost'**
  String excludesNoCost(Object amount);

  /// No description provided for @percentOfSales.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of sales'**
  String percentOfSales(Object percent);

  /// No description provided for @salesMinusCost.
  ///
  /// In en, this message translates to:
  /// **'Sales minus cost'**
  String get salesMinusCost;

  /// No description provided for @stockValueNow.
  ///
  /// In en, this message translates to:
  /// **'Stock value now'**
  String get stockValueNow;

  /// No description provided for @itemsWithNoCost.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item with no cost} other{{count} items with no cost}}'**
  String itemsWithNoCost(num count);

  /// No description provided for @atAverageCost.
  ///
  /// In en, this message translates to:
  /// **'At average cost'**
  String get atAverageCost;

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'Per month'**
  String get perMonth;

  /// No description provided for @perDay.
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get perDay;

  /// No description provided for @nothingSoldInPeriod.
  ///
  /// In en, this message translates to:
  /// **'Nothing sold in this period'**
  String get nothingSoldInPeriod;

  /// No description provided for @qtySold.
  ///
  /// In en, this message translates to:
  /// **'{qty} sold'**
  String qtySold(Object qty);

  /// No description provided for @allProductsReport.
  ///
  /// In en, this message translates to:
  /// **'All products: bought, sold, profit'**
  String get allProductsReport;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String daysCount(Object days);

  /// No description provided for @everythingSold.
  ///
  /// In en, this message translates to:
  /// **'Every product in stock sold at least once in the last {days} days.'**
  String everythingSold(Object days);

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all {count}'**
  String seeAll(Object count);

  /// No description provided for @noPurchasesInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No purchases in this period'**
  String get noPurchasesInPeriod;

  /// No description provided for @tapChartHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the chart to see values'**
  String get tapChartHint;

  /// No description provided for @bought.
  ///
  /// In en, this message translates to:
  /// **'Bought'**
  String get bought;

  /// No description provided for @productReport.
  ///
  /// In en, this message translates to:
  /// **'Product report'**
  String get productReport;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort: {by}'**
  String sortBy(Object by);

  /// No description provided for @noCost.
  ///
  /// In en, this message translates to:
  /// **'No cost'**
  String get noCost;

  /// No description provided for @loss.
  ///
  /// In en, this message translates to:
  /// **'Loss'**
  String get loss;

  /// No description provided for @neverSold.
  ///
  /// In en, this message translates to:
  /// **'Never sold'**
  String get neverSold;

  /// No description provided for @lastSoldAgo.
  ///
  /// In en, this message translates to:
  /// **'Last sold {date} ({days} days ago)'**
  String lastSoldAgo(Object date, Object days);

  /// No description provided for @inStockLower.
  ///
  /// In en, this message translates to:
  /// **'in stock'**
  String get inStockLower;

  /// No description provided for @errNotABackup.
  ///
  /// In en, this message translates to:
  /// **'This file is not a Stockora backup.'**
  String get errNotABackup;

  /// No description provided for @errBackupTooNew.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of the app. Update the app first.'**
  String get errBackupTooNew;

  /// No description provided for @errBackupDamaged.
  ///
  /// In en, this message translates to:
  /// **'This backup file is damaged. Nothing was changed.'**
  String get errBackupDamaged;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get backupRestore;

  /// No description provided for @backupRestoreHint.
  ///
  /// In en, this message translates to:
  /// **'Keep a copy of all your data safe'**
  String get backupRestoreHint;

  /// No description provided for @saveBackup.
  ///
  /// In en, this message translates to:
  /// **'Save a backup'**
  String get saveBackup;

  /// No description provided for @saveBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Saves all products, suppliers, purchases and sales in one file. Keep it in a folder on this phone (like Downloads), or send it to WhatsApp, Google Drive or email so it is safe even if this phone is lost.'**
  String get saveBackupHint;

  /// No description provided for @saveBackupButton.
  ///
  /// In en, this message translates to:
  /// **'Save to phone'**
  String get saveBackupButton;

  /// No description provided for @shareBackupButton.
  ///
  /// In en, this message translates to:
  /// **'Share (WhatsApp, Drive, email)'**
  String get shareBackupButton;

  /// No description provided for @chooseBackupFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose where to save the backup'**
  String get chooseBackupFolder;

  /// No description provided for @noBackupYet.
  ///
  /// In en, this message translates to:
  /// **'No backup saved yet'**
  String get noBackupYet;

  /// No description provided for @lastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String lastBackup(Object date);

  /// No description provided for @backupShareSubject.
  ///
  /// In en, this message translates to:
  /// **'{shop} backup'**
  String backupShareSubject(Object shop);

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get backupSaved;

  /// No description provided for @restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore from a backup'**
  String get restoreBackup;

  /// No description provided for @restoreBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Use this on a new phone, or to go back to a saved copy. All data on this phone is replaced by the backup.'**
  String get restoreBackupHint;

  /// No description provided for @restoreBackupButton.
  ///
  /// In en, this message translates to:
  /// **'Choose backup file'**
  String get restoreBackupButton;

  /// No description provided for @chooseBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a Stockora backup'**
  String get chooseBackupFile;

  /// No description provided for @restoreQ.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get restoreQ;

  /// No description provided for @backupFrom.
  ///
  /// In en, this message translates to:
  /// **'{shop}, saved on {date}.'**
  String backupFrom(Object date, Object shop);

  /// No description provided for @backupContents.
  ///
  /// In en, this message translates to:
  /// **'{products} products, {purchases} purchases, {sales} sales.'**
  String backupContents(Object products, Object purchases, Object sales);

  /// No description provided for @restoreReplaces.
  ///
  /// In en, this message translates to:
  /// **'All data now on this phone will be replaced.'**
  String get restoreReplaces;

  /// No description provided for @restoreButton.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreButton;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get restoreDone;

  /// No description provided for @restoreOnNewPhone.
  ///
  /// In en, this message translates to:
  /// **'New phone? Restore from a backup'**
  String get restoreOnNewPhone;

  /// No description provided for @reportSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get reportSummary;

  /// No description provided for @reportPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get reportPeriod;

  /// No description provided for @reportCreated.
  ///
  /// In en, this message translates to:
  /// **'Created on'**
  String get reportCreated;

  /// No description provided for @reportCreatedOn.
  ///
  /// In en, this message translates to:
  /// **'Created on {date}'**
  String reportCreatedOn(Object date);

  /// No description provided for @billsLabel.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get billsLabel;

  /// No description provided for @salesWithNoCost.
  ///
  /// In en, this message translates to:
  /// **'Sales with no cost (not in profit)'**
  String get salesWithNoCost;

  /// No description provided for @purchaseBills.
  ///
  /// In en, this message translates to:
  /// **'Purchase bills'**
  String get purchaseBills;

  /// No description provided for @reportProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get reportProducts;

  /// No description provided for @reportStockNow.
  ///
  /// In en, this message translates to:
  /// **'Stock now'**
  String get reportStockNow;

  /// No description provided for @colCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get colCode;

  /// No description provided for @colUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get colUnit;

  /// No description provided for @colBoughtQty.
  ///
  /// In en, this message translates to:
  /// **'Bought qty'**
  String get colBoughtQty;

  /// No description provided for @colBoughtValue.
  ///
  /// In en, this message translates to:
  /// **'Bought ₹'**
  String get colBoughtValue;

  /// No description provided for @colSoldQty.
  ///
  /// In en, this message translates to:
  /// **'Sold qty'**
  String get colSoldQty;

  /// No description provided for @colSalesValue.
  ///
  /// In en, this message translates to:
  /// **'Sales ₹'**
  String get colSalesValue;

  /// No description provided for @colSaleNo.
  ///
  /// In en, this message translates to:
  /// **'Sale #'**
  String get colSaleNo;

  /// No description provided for @colQty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get colQty;

  /// No description provided for @colRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get colRate;

  /// No description provided for @colRatePer.
  ///
  /// In en, this message translates to:
  /// **'Rate per'**
  String get colRatePer;

  /// No description provided for @colWeightKg.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get colWeightKg;

  /// No description provided for @pageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String pageOf(Object page, Object total);

  /// No description provided for @billNoValue.
  ///
  /// In en, this message translates to:
  /// **'Bill no. {no}'**
  String billNoValue(Object no);

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @item.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get item;

  /// No description provided for @billThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Please visit again.'**
  String get billThanks;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @exportReport.
  ///
  /// In en, this message translates to:
  /// **'Export this report'**
  String get exportReport;

  /// No description provided for @exportExcel.
  ///
  /// In en, this message translates to:
  /// **'Excel sheet (.xlsx)'**
  String get exportExcel;

  /// No description provided for @exportExcelHint.
  ///
  /// In en, this message translates to:
  /// **'Products, sales, purchases and stock, ready to sort and total'**
  String get exportExcelHint;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get exportPdf;

  /// No description provided for @exportPdfHint.
  ///
  /// In en, this message translates to:
  /// **'Summary and product table, ready to print or send'**
  String get exportPdfHint;

  /// No description provided for @preparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get preparing;

  /// No description provided for @bill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get bill;

  /// No description provided for @printBill.
  ///
  /// In en, this message translates to:
  /// **'Print bill'**
  String get printBill;

  /// No description provided for @printBillHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a printer, or save as PDF'**
  String get printBillHint;

  /// No description provided for @shareBill.
  ///
  /// In en, this message translates to:
  /// **'Send bill'**
  String get shareBill;

  /// No description provided for @shareBillHint.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp, email and more'**
  String get shareBillHint;

  /// No description provided for @printOrSendBill.
  ///
  /// In en, this message translates to:
  /// **'Print or send bill'**
  String get printOrSendBill;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @appLockOnHint.
  ///
  /// In en, this message translates to:
  /// **'On: a PIN is needed to open the app'**
  String get appLockOnHint;

  /// No description provided for @appLockOffHint.
  ///
  /// In en, this message translates to:
  /// **'Off: anyone with this phone can open the app'**
  String get appLockOffHint;

  /// No description provided for @lockWithPin.
  ///
  /// In en, this message translates to:
  /// **'Lock the app with a PIN'**
  String get lockWithPin;

  /// No description provided for @lockWithPinHint.
  ///
  /// In en, this message translates to:
  /// **'The app asks for the PIN when it opens, and again after it has been in the background for a minute.'**
  String get lockWithPinHint;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// No description provided for @unlockWithFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Unlock with fingerprint'**
  String get unlockWithFingerprint;

  /// No description provided for @fingerprintHint.
  ///
  /// In en, this message translates to:
  /// **'Uses the fingerprints saved on this phone.'**
  String get fingerprintHint;

  /// No description provided for @fingerprintNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint is not set up on this phone.'**
  String get fingerprintNotSetUp;

  /// No description provided for @forgotPinHint.
  ///
  /// In en, this message translates to:
  /// **'Forgot your PIN? Tap \"Forgot PIN\" on the lock screen and open the app with this phone\'s own screen lock.'**
  String get forgotPinHint;

  /// No description provided for @forgotPin.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN'**
  String get forgotPin;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get enterPin;

  /// No description provided for @enterCurrentPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN'**
  String get enterCurrentPin;

  /// No description provided for @chooseNewPin.
  ///
  /// In en, this message translates to:
  /// **'Choose a 4-digit PIN'**
  String get chooseNewPin;

  /// No description provided for @confirmNewPin.
  ///
  /// In en, this message translates to:
  /// **'Enter the same PIN again'**
  String get confirmNewPin;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The PINs did not match. Try again.'**
  String get pinMismatch;

  /// No description provided for @wrongPin.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN. Try again.'**
  String get wrongPin;

  /// No description provided for @tooManyTries.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong tries. Wait {seconds} seconds.'**
  String tooManyTries(Object seconds);

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock the app'**
  String get unlockReason;

  /// No description provided for @appLockTurnedOn.
  ///
  /// In en, this message translates to:
  /// **'App lock is on'**
  String get appLockTurnedOn;

  /// No description provided for @appLockTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'App lock is off'**
  String get appLockTurnedOff;

  /// No description provided for @pinChanged.
  ///
  /// In en, this message translates to:
  /// **'PIN changed'**
  String get pinChanged;

  /// No description provided for @useFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint'**
  String get useFingerprint;

  /// No description provided for @eraseDigit.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get eraseDigit;

  /// No description provided for @phoneLockNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'This phone has no screen lock set up, so the PIN cannot be skipped.'**
  String get phoneLockNotSetUp;

  /// No description provided for @itemNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get itemNumber;

  /// No description provided for @itemNumberHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 12'**
  String get itemNumberHint;

  /// No description provided for @itemNumberHelper.
  ///
  /// In en, this message translates to:
  /// **'Your shop\'s own number for this item (optional)'**
  String get itemNumberHelper;

  /// No description provided for @itemNumberSaleHelper.
  ///
  /// In en, this message translates to:
  /// **'Saved on the product and printed on the bill'**
  String get itemNumberSaleHelper;

  /// No description provided for @itemNoValue.
  ///
  /// In en, this message translates to:
  /// **'No. {number}'**
  String itemNoValue(Object number);

  /// No description provided for @colItemNo.
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get colItemNo;

  /// No description provided for @purchasePrice.
  ///
  /// In en, this message translates to:
  /// **'Purchase price'**
  String get purchasePrice;

  /// No description provided for @purchaseRateValue.
  ///
  /// In en, this message translates to:
  /// **'{price} {per}'**
  String purchaseRateValue(Object per, Object price);

  /// No description provided for @purchaseCostEach.
  ///
  /// In en, this message translates to:
  /// **'That is {price} {per}'**
  String purchaseCostEach(Object per, Object price);

  /// No description provided for @boughtOnDate.
  ///
  /// In en, this message translates to:
  /// **'Bought on {date}'**
  String boughtOnDate(Object date);

  /// No description provided for @shopNameTamil.
  ///
  /// In en, this message translates to:
  /// **'Shop name in Tamil'**
  String get shopNameTamil;

  /// No description provided for @shopNameTamilHelper.
  ///
  /// In en, this message translates to:
  /// **'Optional. Printed below the shop name on bills'**
  String get shopNameTamilHelper;

  /// No description provided for @costPriceHelper.
  ///
  /// In en, this message translates to:
  /// **'What you paid for one. Shown when you make a sale, until you record a purchase'**
  String get costPriceHelper;

  /// No description provided for @costFromProduct.
  ///
  /// In en, this message translates to:
  /// **'Price entered on the product'**
  String get costFromProduct;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
