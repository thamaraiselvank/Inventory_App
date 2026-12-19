// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'Stockora';

  @override
  String get today => 'இன்று';

  @override
  String get yesterday => 'நேற்று';

  @override
  String get rangeAll => 'எல்லா நாட்களும்';

  @override
  String get rangeLast7Days => 'கடந்த 7 நாட்கள்';

  @override
  String get rangeThisMonth => 'இந்த மாதம்';

  @override
  String get rangeCustom => 'தேதிகளைத் தேர்வு செய்…';

  @override
  String get rangeTitle => 'காட்டு';

  @override
  String get unitPcs => 'எண்';

  @override
  String get unitSets => 'செட்';

  @override
  String get unitDozen => 'டஜன்';

  @override
  String get unitKg => 'கிலோ';

  @override
  String get unitPieceName => 'எண் (பீஸ்)';

  @override
  String get unitSetName => 'செட்';

  @override
  String get unitDozenName => 'டஜன்';

  @override
  String get unitKgName => 'கிலோகிராம்';

  @override
  String get reasonDamaged => 'சேதம்';

  @override
  String get reasonLost => 'காணவில்லை';

  @override
  String get reasonReturn => 'வாடிக்கையாளர் திருப்பியது';

  @override
  String get reasonCount => 'எண்ணிக்கை திருத்தம்';

  @override
  String get reasonOther => 'மற்றவை';

  @override
  String get tabStock => 'இருப்பு';

  @override
  String get tabPurchase => 'கொள்முதல்';

  @override
  String get tabSale => 'விற்பனை';

  @override
  String get tabReports => 'அறிக்கை';

  @override
  String get tabMore => 'மேலும்';

  @override
  String get addProduct => 'பொருள் சேர்';

  @override
  String get newPurchase => 'புதிய கொள்முதல்';

  @override
  String get newSale => 'புதிய விற்பனை';

  @override
  String get cancel => 'ரத்து';

  @override
  String get delete => 'நீக்கு';

  @override
  String get edit => 'திருத்து';

  @override
  String get save => 'சேமி';

  @override
  String get clear => 'அழி';

  @override
  String get ok => 'சரி';

  @override
  String somethingWrong(Object error) {
    return 'ஏதோ தவறு நடந்தது: $error';
  }

  @override
  String get somethingWrongShort => 'ஏதோ தவறு நடந்தது.';

  @override
  String get dateLabel => 'தேதி';

  @override
  String get inactive => 'செயலற்றது';

  @override
  String get outOfStock => 'இருப்பு இல்லை';

  @override
  String get lowStock => 'குறைந்த இருப்பு';

  @override
  String get notSet => 'அமைக்கவில்லை';

  @override
  String billNo(Object no) {
    return 'பில் $no';
  }

  @override
  String get errEnterQty => 'அளவை உள்ளிடவும்.';

  @override
  String get errChooseReason => 'காரணத்தைத் தேர்வு செய்யவும்.';

  @override
  String get errChooseProduct => 'பொருளைத் தேர்வு செய்யவும்.';

  @override
  String errWholeQty(Object product) {
    return '$product அளவு முழு எண்ணாக இருக்க வேண்டும்.';
  }

  @override
  String get errEnterCode => 'பொருள் குறியீட்டை உள்ளிடவும்.';

  @override
  String get errEnterProductName => 'பொருளின் பெயரை உள்ளிடவும்.';

  @override
  String get errOpeningNegative =>
      'தொடக்க இருப்பு எதிர்மறையாக இருக்க முடியாது.';

  @override
  String errOpeningWhole(Object unit) {
    return 'தொடக்க இருப்பு முழு எண்ணாக ($unit) இருக்க வேண்டும்.';
  }

  @override
  String errCodeUsed(Object code, Object product) {
    return 'குறியீடு $code ஏற்கனவே $product க்குப் பயன்படுத்தப்பட்டுள்ளது. ஒவ்வொரு பொருளுக்கும் தனிக் குறியீடு தேவை.';
  }

  @override
  String get errProductNotFound => 'பொருள் கிடைக்கவில்லை.';

  @override
  String get errUnitLocked =>
      'கொள்முதல் அல்லது விற்பனை பதிவான பிறகு அலகை மாற்ற முடியாது.';

  @override
  String get errProductHasHistory =>
      'இந்தப் பொருளுக்கு கொள்முதல் அல்லது விற்பனை வரலாறு உள்ளது, எனவே நீக்க முடியாது. பதிலாக செயலற்றதாகக் குறிக்கவும்.';

  @override
  String get errAddItem => 'குறைந்தது ஒரு பொருளைச் சேர்க்கவும்.';

  @override
  String get errChooseSupplier => 'சப்ளையரைத் தேர்வு செய்யவும்.';

  @override
  String get errProductGone => 'இந்தப் பதிவில் உள்ள ஒரு பொருள் இப்போது இல்லை.';

  @override
  String errEnterQtyFor(Object product) {
    return '$product க்கு அளவை உள்ளிடவும்.';
  }

  @override
  String errEnterWeightFor(Object product) {
    return '$product க்கு எடையை (கிலோ) உள்ளிடவும்.';
  }

  @override
  String errPriceNegative(Object product) {
    return '$product விலை எதிர்மறையாக இருக்க முடியாது.';
  }

  @override
  String get errPurchaseNotFound => 'கொள்முதல் கிடைக்கவில்லை.';

  @override
  String errPurchaseDeleteSold(Object detail) {
    return 'இந்தக் கொள்முதலின் சில பொருட்கள் ஏற்கனவே விற்கப்பட்டதால் நீக்க முடியாது. $detail';
  }

  @override
  String errAddedTwice(Object product) {
    return '$product இரண்டு முறை சேர்க்கப்பட்டுள்ளது. ஒரே வரியாக இணைக்கவும்.';
  }

  @override
  String get errSaleNotFound => 'விற்பனை கிடைக்கவில்லை.';

  @override
  String get errEnterShopName => 'கடையின் பெயரை உள்ளிடவும்.';

  @override
  String errNotEnoughStock(Object date, Object product, Object qty) {
    return '$date அன்று $product போதுமான இருப்பு இல்லை. இருப்பு $qty ஆகிவிடும்.';
  }

  @override
  String get errEnterSupplierName => 'சப்ளையர் பெயரை உள்ளிடவும்.';

  @override
  String errSupplierExists(Object name) {
    return '\"$name\" என்ற சப்ளையர் ஏற்கனவே உள்ளார்.';
  }

  @override
  String get errSupplierHasPurchases =>
      'இந்த சப்ளையரிடம் கொள்முதல் பதிவாகியுள்ளதால் நீக்க முடியாது. பதிலாக செயலற்றதாகக் குறிக்கவும்.';

  @override
  String get chooseProduct => 'பொருளைத் தேர்வு செய்';

  @override
  String get addNewProduct => 'புதிய பொருள் சேர்';

  @override
  String addNewProductNamed(Object name) {
    return 'புதிய பொருள் \"$name\" சேர்';
  }

  @override
  String get noMatchingProduct => 'பொருந்தும் பொருள் இல்லை';

  @override
  String get added => 'சேர்க்கப்பட்டது';

  @override
  String get searchCodeOrName => 'குறியீடு அல்லது பெயரால் தேடு';

  @override
  String get chooseSupplier => 'சப்ளையரைத் தேர்வு செய்';

  @override
  String get searchSupplier => 'சப்ளையரைத் தேடு';

  @override
  String get addNewSupplier => 'புதிய சப்ளையர் சேர்';

  @override
  String addNewSupplierNamed(Object name) {
    return 'புதிய சப்ளையர் \"$name\" சேர்';
  }

  @override
  String get noMatchingSupplier => 'பொருந்தும் சப்ளையர் இல்லை';

  @override
  String get showInactiveProducts => 'செயலற்ற பொருட்களையும் காட்டு';

  @override
  String get todaysSales => 'இன்றைய விற்பனை';

  @override
  String billCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பில்கள்',
      one: '1 பில்',
    );
    return '$_temp0';
  }

  @override
  String get salesThisMonth => 'இந்த மாத விற்பனை';

  @override
  String get boughtThisMonth => 'இந்த மாத கொள்முதல்';

  @override
  String get allItems => 'அனைத்தும்';

  @override
  String noProductMatches(Object query) {
    return '\"$query\" க்கு பொருந்தும் பொருள் இல்லை';
  }

  @override
  String get tryAnotherCodeOrName =>
      'வேறு குறியீடு அல்லது பெயரை முயற்சிக்கவும்.';

  @override
  String get nothingHere => 'இங்கு எதுவும் இல்லை';

  @override
  String get allProductsEnoughStock =>
      'எல்லாப் பொருட்களுக்கும் போதுமான இருப்பு உள்ளது.';

  @override
  String get noProductsYet => 'இன்னும் பொருட்கள் இல்லை';

  @override
  String get noProductsYetHint =>
      'முதல் பொருளைச் சேர்க்க \"பொருள் சேர்\" தட்டவும்.';

  @override
  String get perPiece => 'ஒன்றுக்கு';

  @override
  String get perSet => 'ஒரு செட்டுக்கு';

  @override
  String get perDozen => 'ஒரு டஜனுக்கு';

  @override
  String get perKg => 'ஒரு கிலோவுக்கு';

  @override
  String get enterNumberEg => 'எண்ணை உள்ளிடவும், எ.கா. 2.5';

  @override
  String get enterWholeNumber => 'முழு எண்ணை உள்ளிடவும்';

  @override
  String alreadyUsedBy(Object product) {
    return 'ஏற்கனவே $product க்குப் பயன்படுத்தப்பட்டுள்ளது';
  }

  @override
  String get productUpdated => 'பொருள் புதுப்பிக்கப்பட்டது';

  @override
  String nameAdded(Object name) {
    return '$name சேர்க்கப்பட்டது';
  }

  @override
  String get saveChanges => 'மாற்றங்களைச் சேமி';

  @override
  String get editProduct => 'பொருளைத் திருத்து';

  @override
  String get product => 'பொருள்';

  @override
  String get productCodeRequired => 'பொருள் குறியீடு *';

  @override
  String get productCodeHint => 'எ.கா. TB-01';

  @override
  String get productCodeHelper => 'ஒவ்வொரு பொருளுக்கும் தனியாக இருக்க வேண்டும்';

  @override
  String get pleaseEnterCode => 'பொருள் குறியீட்டை உள்ளிடவும்';

  @override
  String get productNameRequired => 'பொருளின் பெயர் *';

  @override
  String get productNameHint => 'எ.கா. டிபன் பாக்ஸ்';

  @override
  String get pleaseEnterProductName => 'பொருளின் பெயரை உள்ளிடவும்';

  @override
  String get sizeVariant => 'அளவு / வகை';

  @override
  String get sizeHint => 'எ.கா. 3 அடுக்கு';

  @override
  String get countStockIn => 'இருப்பை எண்ணும் அலகு';

  @override
  String get unitLockedHint =>
      'கொள்முதல் அல்லது விற்பனை பதிவான பிறகு அலகை மாற்ற முடியாது.';

  @override
  String get openingStock => 'தொடக்க இருப்பு';

  @override
  String get alreadyInShop => 'கடையில் ஏற்கனவே உள்ளது';

  @override
  String get lowStockAlert => 'குறைந்த இருப்பு எச்சரிக்கை';

  @override
  String get optional => 'விருப்பத்திற்குரியது';

  @override
  String get warnAtOrBelow => 'இதற்குக் கீழே எச்சரிக்கை';

  @override
  String get price => 'விலை';

  @override
  String get sellingPrice => 'விற்பனை விலை';

  @override
  String get sellingPriceHelper => 'விற்பனையின் போது தானாக நிரப்பப்படும்';

  @override
  String get enterValidAmount => 'சரியான தொகையை உள்ளிடவும்';

  @override
  String get category => 'பிரிவு';

  @override
  String get categoryHint => 'எ.கா. டிபன்';

  @override
  String get unitOnePiece => 'எண்';

  @override
  String get unitOneSet => 'செட்';

  @override
  String get unitOneDozen => 'டஜன்';

  @override
  String get productNotFound => 'பொருள் கிடைக்கவில்லை';

  @override
  String markedInactive(Object name) {
    return '$name செயலற்றதாகக் குறிக்கப்பட்டது';
  }

  @override
  String activeAgain(Object name) {
    return '$name மீண்டும் செயலில் உள்ளது';
  }

  @override
  String get deleteProductQ => 'பொருளை நீக்கவா?';

  @override
  String willBeRemoved(Object name) {
    return '$name நீக்கப்படும்.';
  }

  @override
  String get productDeleted => 'பொருள் நீக்கப்பட்டது';

  @override
  String get adjustStock => 'இருப்பைச் சரிசெய்';

  @override
  String get markInactive => 'செயலற்றதாகக் குறி';

  @override
  String get markActive => 'செயலில் உள்ளதாகக் குறி';

  @override
  String get inStock => 'இருப்பில்';

  @override
  String get stockValue => 'இருப்பு மதிப்பு';

  @override
  String get buyingSelling => 'வாங்குதல் & விற்பனை';

  @override
  String get averageCost => 'சராசரி அடக்க விலை';

  @override
  String get notBoughtYet => 'இன்னும் வாங்கவில்லை';

  @override
  String get lastBought => 'கடைசியாக வாங்கியது';

  @override
  String marginPer(Object amount, Object per) {
    return 'லாபம் $amount $per';
  }

  @override
  String get totalBought => 'மொத்தம் வாங்கியது';

  @override
  String get totalSold => 'மொத்தம் விற்றது';

  @override
  String lastSale(Object date) {
    return 'கடைசி விற்பனை: $date';
  }

  @override
  String atQty(Object qty) {
    return '$qty இல்';
  }

  @override
  String get purchasePriceTrend => 'கொள்முதல் விலைப் போக்கு';

  @override
  String historyCount(Object count) {
    return 'வரலாறு ($count)';
  }

  @override
  String get noHistoryYet =>
      'இன்னும் கொள்முதல் அல்லது விற்பனை இல்லை. அவை தேதியுடன் இங்கே காட்டப்படும்.';

  @override
  String boughtFrom(Object name) {
    return '$name இடம் வாங்கியது';
  }

  @override
  String get sold => 'விற்றது';

  @override
  String soldTo(Object name) {
    return '$name க்கு விற்றது';
  }

  @override
  String adjustedReason(Object reason) {
    return 'சரிசெய்தல்: $reason';
  }

  @override
  String stockAfter(Object qty) {
    return 'இருப்பு $qty';
  }

  @override
  String get purchases => 'கொள்முதல்கள்';

  @override
  String get purchase => 'கொள்முதல்';

  @override
  String purchaseCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கொள்முதல்கள்',
      one: '1 கொள்முதல்',
    );
    return '$_temp0';
  }

  @override
  String get noPurchases => 'கொள்முதல் இல்லை';

  @override
  String get noPurchasesHint => 'நீங்கள் பதியும் கொள்முதல்கள் இங்கே தெரியும்.';

  @override
  String totalAmount(Object amount) {
    return 'மொத்தம் $amount';
  }

  @override
  String get total => 'மொத்தம்';

  @override
  String itemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பொருட்கள்',
      one: '1 பொருள்',
    );
    return '$_temp0';
  }

  @override
  String get deletePurchaseQ => 'கொள்முதலை நீக்கவா?';

  @override
  String get deletePurchaseMsg =>
      'இந்தக் கொள்முதலில் சேர்ந்த இருப்பு மீண்டும் குறைக்கப்படும்.';

  @override
  String get purchaseDeleted => 'கொள்முதல் நீக்கப்பட்டது';

  @override
  String get notes => 'குறிப்புகள்';

  @override
  String get purchaseUpdated => 'கொள்முதல் புதுப்பிக்கப்பட்டது';

  @override
  String purchaseSaved(Object items) {
    return 'கொள்முதல் சேமிக்கப்பட்டது · $items இருப்பு புதுப்பிக்கப்பட்டது';
  }

  @override
  String get editPurchase => 'கொள்முதலைத் திருத்து';

  @override
  String get supplierRequired => 'சப்ளையர் *';

  @override
  String get supplierBillNo => 'சப்ளையர் பில் எண்';

  @override
  String get items => 'பொருட்கள்';

  @override
  String get noItemsPurchaseHint =>
      'இன்னும் பொருட்கள் இல்லை. வாங்கியதைத் தேர்வு செய்ய \"பொருள் சேர்\" தட்டவும்.';

  @override
  String get addItem => 'பொருள் சேர்';

  @override
  String get savePurchase => 'கொள்முதலைச் சேமி';

  @override
  String get remove => 'நீக்கு';

  @override
  String lastBoughtAt(Object per, Object price) {
    return 'கடைசியாக $price $per க்கு வாங்கியது';
  }

  @override
  String inStockQty(Object qty) {
    return 'இருப்பில் $qty';
  }

  @override
  String get qtyBoughtRequired => 'வாங்கிய அளவு *';

  @override
  String get mustBeMoreThanZero => '0 ஐ விட அதிகமாக இருக்க வேண்டும்';

  @override
  String get priceIs => 'விலை';

  @override
  String get perKgByWeight => 'கிலோவுக்கு (எடைப்படி)';

  @override
  String get totalWeightRequired => 'மொத்த எடை *';

  @override
  String get totalWeightHelper => 'எல்லாப் பொருட்களின் மொத்த எடை';

  @override
  String get enterWeightEg => 'எடையை உள்ளிடவும், எ.கா. 4.5';

  @override
  String get rateRequired => 'விலை *';

  @override
  String get enterRate => 'விலையை உள்ளிடவும்';

  @override
  String get totalCost => 'மொத்த செலவு';

  @override
  String get editedByYou => 'நீங்கள் மாற்றியது';

  @override
  String get calculatedAuto =>
      'தானாகக் கணக்கிடப்பட்டது; நீங்கள் முழுமையாக்கலாம்';

  @override
  String get recalculate => 'மீண்டும் கணக்கிடு';

  @override
  String get addToPurchase => 'கொள்முதலில் சேர்';

  @override
  String get updateItem => 'பொருளைப் புதுப்பி';

  @override
  String get sales => 'விற்பனைகள்';

  @override
  String billsWord(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'பில்கள்',
      one: 'பில்',
    );
    return '$_temp0';
  }

  @override
  String get noSalesInPeriod => 'இந்தக் காலத்தில் விற்பனை இல்லை';

  @override
  String get noSalesHint => 'விற்கும் போது \"புதிய விற்பனை\" தட்டவும்.';

  @override
  String saleNo(Object id) {
    return 'விற்பனை #$id';
  }

  @override
  String get deleteSaleQ => 'விற்பனையை நீக்கவா?';

  @override
  String get deleteSaleMsg =>
      'இந்த விற்பனையின் பொருட்கள் மீண்டும் இருப்பில் சேர்க்கப்படும்.';

  @override
  String get saleDeleted => 'விற்பனை நீக்கப்பட்டது · இருப்பு மீட்கப்பட்டது';

  @override
  String get walkInCustomer => 'நேரடி வாடிக்கையாளர்';

  @override
  String get billTotal => 'பில் மொத்தம்';

  @override
  String get whatWasSold => 'என்ன விற்றது?';

  @override
  String get saleUpdated => 'விற்பனை புதுப்பிக்கப்பட்டது';

  @override
  String saleSaved(Object amount) {
    return 'விற்பனை சேமிக்கப்பட்டது · $amount';
  }

  @override
  String get editSale => 'விற்பனையைத் திருத்து';

  @override
  String get itemsSold => 'விற்ற பொருட்கள்';

  @override
  String get noItemsSaleHint =>
      'இன்னும் பொருட்கள் இல்லை. விற்றதைத் தேர்வு செய்ய \"பொருள் சேர்\" தட்டவும்.';

  @override
  String get addCustomerDetails => 'வாடிக்கையாளர் விவரம் சேர் (விருப்பம்)';

  @override
  String get customerOptional => 'வாடிக்கையாளர் (விருப்பம்)';

  @override
  String get customerName => 'வாடிக்கையாளர் பெயர்';

  @override
  String get customerPhone => 'வாடிக்கையாளர் தொலைபேசி';

  @override
  String get billNoLabel => 'பில் எண்';

  @override
  String get saveSale => 'விற்பனையைச் சேமி';

  @override
  String get available => 'இருப்பு உள்ளது';

  @override
  String get qtySoldRequired => 'விற்ற அளவு *';

  @override
  String onlyInStock(Object qty) {
    return 'இருப்பில் $qty மட்டுமே உள்ளது';
  }

  @override
  String get sellingPriceRequired => 'விற்பனை விலை *';

  @override
  String get enterPrice => 'விலையை உள்ளிடவும்';

  @override
  String get amount => 'தொகை';

  @override
  String get editedDiscount => 'நீங்கள் மாற்றியது (தள்ளுபடி / முழுமையாக்கல்)';

  @override
  String get changeForDiscount => 'தள்ளுபடி தர இதை மாற்றவும்';

  @override
  String get addToSale => 'விற்பனையில் சேர்';

  @override
  String get deleteAdjustmentQ => 'சரிசெய்தலை நீக்கவா?';

  @override
  String deleteAdjustmentMsg(Object product) {
    return '$product இருப்பு முன்பு இருந்தபடி மாற்றப்படும்.';
  }

  @override
  String get adjustmentDeleted => 'சரிசெய்தல் நீக்கப்பட்டது';

  @override
  String get stockAdjustments => 'இருப்புச் சரிசெய்தல்';

  @override
  String get noAdjustments => 'சரிசெய்தல் இல்லை';

  @override
  String get noAdjustmentsHint =>
      'சேதமான, காணாமல் போன, திருப்பித் தந்த பொருட்கள் அல்லது எண்ணிக்கைத் திருத்தத்திற்கு இதைப் பயன்படுத்தவும்.';

  @override
  String get stockAdjusted => 'இருப்பு சரிசெய்யப்பட்டது';

  @override
  String get saveAdjustment => 'சரிசெய்தலைச் சேமி';

  @override
  String get productRequired => 'பொருள் *';

  @override
  String currentStock(Object qty) {
    return 'தற்போதைய இருப்பு: $qty';
  }

  @override
  String get removeStock => 'இருப்பைக் குறை';

  @override
  String get addStock => 'இருப்பைக் கூட்டு';

  @override
  String get qtyRequired => 'அளவு *';

  @override
  String get reasonRequired => 'காரணம் *';

  @override
  String get suppliers => 'சப்ளையர்கள்';

  @override
  String get supplier => 'சப்ளையர்';

  @override
  String get showInactiveSuppliers => 'செயலற்ற சப்ளையர்களையும் காட்டு';

  @override
  String get addSupplier => 'சப்ளையர் சேர்';

  @override
  String get searchNameOrPhone => 'பெயர் அல்லது தொலைபேசியால் தேடு';

  @override
  String get noSuppliersYet => 'இன்னும் சப்ளையர்கள் இல்லை';

  @override
  String get noSuppliersHint =>
      'நீங்கள் வாங்கும் கடைகள் மற்றும் மொத்த விற்பனையாளர்களைச் சேர்க்கவும்.';

  @override
  String get noPurchasesYet => 'இன்னும் கொள்முதல் இல்லை';

  @override
  String lastOn(Object date) {
    return 'கடைசி $date';
  }

  @override
  String get deleteSupplierQ => 'சப்ளையரை நீக்கவா?';

  @override
  String get supplierDeleted => 'சப்ளையர் நீக்கப்பட்டார்';

  @override
  String get supplierNotFound => 'சப்ளையர் கிடைக்கவில்லை';

  @override
  String get supplierUpdated => 'சப்ளையர் புதுப்பிக்கப்பட்டார்';

  @override
  String get editSupplier => 'சப்ளையரைத் திருத்து';

  @override
  String get supplierNameRequired => 'சப்ளையர் பெயர் *';

  @override
  String get phone => 'தொலைபேசி';

  @override
  String get address => 'முகவரி';

  @override
  String get shopDetailsSaved => 'கடை விவரங்கள் சேமிக்கப்பட்டன';

  @override
  String get startUsingApp => 'செயலியைப் பயன்படுத்தத் தொடங்கு';

  @override
  String get shopDetails => 'கடை விவரங்கள்';

  @override
  String get welcome => 'வரவேற்கிறோம்!';

  @override
  String get welcomeHint =>
      'உங்கள் கடையை அமைப்போம். இந்த விவரங்களைப் பின்னர் மாற்றலாம்.';

  @override
  String get shopNameRequired => 'கடையின் பெயர் *';

  @override
  String get ownerName => 'உரிமையாளர் பெயர்';

  @override
  String get gstNumber => 'GST எண்';

  @override
  String get language => 'மொழி';

  @override
  String get languageHint =>
      'செயலியின் பொத்தான்கள், தலைப்புகள் மாறும். நீங்கள் தட்டச்சு செய்த பெயர்கள் அப்படியே இருக்கும்.';

  @override
  String get shop => 'கடை';

  @override
  String get manage => 'நிர்வகி';

  @override
  String get suppliersHint => 'நீங்கள் வாங்கும் நபர்கள், கடைகள்';

  @override
  String get adjustmentsHint =>
      'சேதம், காணாமல் போனது, திருப்பியது அல்லது மறு எண்ணிக்கை';

  @override
  String get appearance => 'தோற்றம்';

  @override
  String get theme => 'தீம்';

  @override
  String get themeSystem => 'கணினி';

  @override
  String get themeLight => 'வெளிர்';

  @override
  String get themeDark => 'இருள்';

  @override
  String get salesOverTime => 'காலவாரியான விற்பனை';

  @override
  String get topSelling => 'அதிகம் விற்பனையானவை';

  @override
  String notSoldInDays(Object days) {
    return '$days நாட்களாக விற்கவில்லை';
  }

  @override
  String get purchasesBySupplier => 'சப்ளையர்வாரியான கொள்முதல்';

  @override
  String get profit => 'லாபம்';

  @override
  String excludesNoCost(Object amount) {
    return 'அடக்க விலை இல்லாத $amount சேர்க்கப்படவில்லை';
  }

  @override
  String percentOfSales(Object percent) {
    return 'விற்பனையில் $percent%';
  }

  @override
  String get salesMinusCost => 'விற்பனை கழித்தல் அடக்கம்';

  @override
  String get stockValueNow => 'தற்போதைய இருப்பு மதிப்பு';

  @override
  String itemsWithNoCost(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'அடக்க விலை இல்லாத $count பொருட்கள்',
      one: 'அடக்க விலை இல்லாத 1 பொருள்',
    );
    return '$_temp0';
  }

  @override
  String get atAverageCost => 'சராசரி அடக்க விலையில்';

  @override
  String get perMonth => 'மாதவாரியாக';

  @override
  String get perDay => 'நாள்வாரியாக';

  @override
  String get nothingSoldInPeriod => 'இந்தக் காலத்தில் எதுவும் விற்கவில்லை';

  @override
  String qtySold(Object qty) {
    return '$qty விற்றது';
  }

  @override
  String get allProductsReport =>
      'எல்லாப் பொருட்கள்: வாங்கியது, விற்றது, லாபம்';

  @override
  String daysCount(Object days) {
    return '$days நாட்கள்';
  }

  @override
  String everythingSold(Object days) {
    return 'கடந்த $days நாட்களில் இருப்பிலுள்ள ஒவ்வொரு பொருளும் குறைந்தது ஒருமுறை விற்றுள்ளது.';
  }

  @override
  String seeAll(Object count) {
    return 'அனைத்தையும் பார் ($count)';
  }

  @override
  String get noPurchasesInPeriod => 'இந்தக் காலத்தில் கொள்முதல் இல்லை';

  @override
  String get tapChartHint => 'மதிப்புகளைப் பார்க்க வரைபடத்தைத் தட்டவும்';

  @override
  String get bought => 'வாங்கியது';

  @override
  String get productReport => 'பொருள் அறிக்கை';

  @override
  String sortBy(Object by) {
    return 'வரிசை: $by';
  }

  @override
  String get noCost => 'அடக்கம் இல்லை';

  @override
  String get loss => 'நஷ்டம்';

  @override
  String get neverSold => 'இதுவரை விற்கவில்லை';

  @override
  String lastSoldAgo(Object date, Object days) {
    return 'கடைசியாக விற்றது $date ($days நாட்களுக்கு முன்)';
  }

  @override
  String get inStockLower => 'இருப்பில்';

  @override
  String get errNotABackup => 'இது Stockora காப்புப் பிரதி கோப்பு அல்ல.';

  @override
  String get errBackupTooNew =>
      'இந்தக் காப்புப் பிரதி புதிய பதிப்பில் உருவாக்கப்பட்டது. முதலில் செயலியைப் புதுப்பிக்கவும்.';

  @override
  String get errBackupDamaged =>
      'இந்தக் காப்புப் பிரதி கோப்பு சேதமடைந்துள்ளது. எதுவும் மாற்றப்படவில்லை.';

  @override
  String get backupRestore => 'காப்புப் பிரதி & மீட்பு';

  @override
  String get backupRestoreHint =>
      'உங்கள் எல்லாத் தரவின் நகலையும் பாதுகாப்பாக வையுங்கள்';

  @override
  String get saveBackup => 'காப்புப் பிரதி சேமி';

  @override
  String get saveBackupHint =>
      'எல்லாப் பொருட்கள், சப்ளையர்கள், கொள்முதல், விற்பனை அனைத்தையும் ஒரே கோப்பில் சேமிக்கும். இந்த ஃபோனில் ஒரு கோப்புறையில் (Downloads போல) வைக்கலாம், அல்லது ஃபோன் தொலைந்தாலும் பாதுகாப்பாக இருக்க WhatsApp, Google Drive அல்லது மின்னஞ்சலுக்கு அனுப்பலாம்.';

  @override
  String get saveBackupButton => 'ஃபோனில் சேமி';

  @override
  String get shareBackupButton => 'பகிர் (WhatsApp, Drive, மின்னஞ்சல்)';

  @override
  String get chooseBackupFolder =>
      'காப்புப் பிரதியை எங்கே சேமிப்பது என்று தேர்ந்தெடுக்கவும்';

  @override
  String get noBackupYet => 'இன்னும் காப்புப் பிரதி சேமிக்கவில்லை';

  @override
  String lastBackup(Object date) {
    return 'கடைசி காப்புப் பிரதி: $date';
  }

  @override
  String backupShareSubject(Object shop) {
    return '$shop காப்புப் பிரதி';
  }

  @override
  String get backupSaved => 'காப்புப் பிரதி சேமிக்கப்பட்டது';

  @override
  String get restoreBackup => 'காப்புப் பிரதியிலிருந்து மீட்டெடு';

  @override
  String get restoreBackupHint =>
      'புதிய ஃபோனில், அல்லது சேமித்த நகலுக்குத் திரும்ப இதைப் பயன்படுத்துங்கள். இந்த ஃபோனின் எல்லாத் தரவும் காப்புப் பிரதியால் மாற்றப்படும்.';

  @override
  String get restoreBackupButton => 'காப்புப் பிரதி கோப்பைத் தேர்வு செய்';

  @override
  String get chooseBackupFile => 'Stockora காப்புப் பிரதியைத் தேர்வு செய்';

  @override
  String get restoreQ => 'இந்தக் காப்புப் பிரதியை மீட்டெடுக்கவா?';

  @override
  String backupFrom(Object date, Object shop) {
    return '$shop, $date அன்று சேமித்தது.';
  }

  @override
  String backupContents(Object products, Object purchases, Object sales) {
    return '$products பொருட்கள், $purchases கொள்முதல், $sales விற்பனை.';
  }

  @override
  String get restoreReplaces =>
      'இப்போது இந்த ஃபோனிலுள்ள எல்லாத் தரவும் மாற்றப்படும்.';

  @override
  String get restoreButton => 'மீட்டெடு';

  @override
  String get restoreDone => 'காப்புப் பிரதி மீட்டெடுக்கப்பட்டது';

  @override
  String get restoreOnNewPhone =>
      'புதிய ஃபோனா? காப்புப் பிரதியிலிருந்து மீட்டெடு';

  @override
  String get reportSummary => 'சுருக்கம்';

  @override
  String get reportPeriod => 'காலம்';

  @override
  String get reportCreated => 'உருவாக்கிய தேதி';

  @override
  String reportCreatedOn(Object date) {
    return '$date அன்று உருவாக்கப்பட்டது';
  }

  @override
  String get billsLabel => 'பில்கள்';

  @override
  String get salesWithNoCost =>
      'அடக்க விலை இல்லாத விற்பனை (லாபத்தில் சேர்க்கவில்லை)';

  @override
  String get purchaseBills => 'கொள்முதல் பில்கள்';

  @override
  String get reportProducts => 'பொருட்கள்';

  @override
  String get reportStockNow => 'தற்போதைய இருப்பு';

  @override
  String get colCode => 'குறியீடு';

  @override
  String get colUnit => 'அலகு';

  @override
  String get colBoughtQty => 'வாங்கிய அளவு';

  @override
  String get colBoughtValue => 'வாங்கியது ₹';

  @override
  String get colSoldQty => 'விற்ற அளவு';

  @override
  String get colSalesValue => 'விற்பனை ₹';

  @override
  String get colSaleNo => 'விற்பனை #';

  @override
  String get colQty => 'அளவு';

  @override
  String get colRate => 'விலை';

  @override
  String get colRatePer => 'விலை அலகு';

  @override
  String get colWeightKg => 'எடை (கிலோ)';

  @override
  String pageOf(Object page, Object total) {
    return 'பக்கம் $page / $total';
  }

  @override
  String billNoValue(Object no) {
    return 'பில் எண் $no';
  }

  @override
  String get customer => 'வாடிக்கையாளர்';

  @override
  String get item => 'பொருள்';

  @override
  String get billThanks => 'நன்றி! மீண்டும் வருக.';

  @override
  String get export => 'ஏற்றுமதி';

  @override
  String get exportReport => 'இந்த அறிக்கையை ஏற்றுமதி செய்';

  @override
  String get exportExcel => 'எக்செல் தாள் (.xlsx)';

  @override
  String get exportExcelHint =>
      'பொருட்கள், விற்பனை, கொள்முதல், இருப்பு — வரிசைப்படுத்தவும் கூட்டவும் தயார்';

  @override
  String get exportPdf => 'PDF';

  @override
  String get exportPdfHint =>
      'சுருக்கமும் பொருள் அட்டவணையும் — அச்சிட அல்லது அனுப்பத் தயார்';

  @override
  String get preparing => 'தயாராகிறது…';

  @override
  String get bill => 'பில்';

  @override
  String get printBill => 'பில் அச்சிடு';

  @override
  String get printBillHint =>
      'அச்சுப்பொறியைத் தேர்வு செய், அல்லது PDF ஆகச் சேமி';

  @override
  String get shareBill => 'பில் அனுப்பு';

  @override
  String get shareBillHint => 'WhatsApp, மின்னஞ்சல் மற்றும் பல';

  @override
  String get printOrSendBill => 'பில் அச்சிடு அல்லது அனுப்பு';

  @override
  String get security => 'பாதுகாப்பு';

  @override
  String get appLock => 'செயலி பூட்டு';

  @override
  String get appLockOnHint => 'இயக்கத்தில்: செயலியைத் திறக்க PIN தேவை';

  @override
  String get appLockOffHint =>
      'நிறுத்தத்தில்: இந்த போன் உள்ள யாரும் செயலியைத் திறக்கலாம்';

  @override
  String get lockWithPin => 'PIN மூலம் செயலியைப் பூட்டு';

  @override
  String get lockWithPinHint =>
      'செயலியைத் திறக்கும்போதும், ஒரு நிமிடம் பின்னணியில் இருந்த பிறகும் PIN கேட்கும்.';

  @override
  String get changePin => 'PIN-ஐ மாற்று';

  @override
  String get unlockWithFingerprint => 'கைரேகை மூலம் திற';

  @override
  String get fingerprintHint =>
      'இந்த போனில் சேமித்த கைரேகைகளைப் பயன்படுத்தும்.';

  @override
  String get fingerprintNotSetUp => 'இந்த போனில் கைரேகை அமைக்கப்படவில்லை.';

  @override
  String get forgotPinHint =>
      'PIN மறந்துவிட்டதா? பூட்டுத் திரையில் \"PIN மறந்துவிட்டது\" என்பதைத் தட்டி, இந்த போனின் திரைப் பூட்டு மூலம் செயலியைத் திறக்கலாம்.';

  @override
  String get forgotPin => 'PIN மறந்துவிட்டது';

  @override
  String get enterPin => 'PIN-ஐ உள்ளிடவும்';

  @override
  String get enterCurrentPin => 'தற்போதைய PIN-ஐ உள்ளிடவும்';

  @override
  String get chooseNewPin => '4 இலக்க PIN-ஐத் தேர்ந்தெடுக்கவும்';

  @override
  String get confirmNewPin => 'அதே PIN-ஐ மீண்டும் உள்ளிடவும்';

  @override
  String get pinMismatch => 'PIN-கள் பொருந்தவில்லை. மீண்டும் முயலவும்.';

  @override
  String get wrongPin => 'தவறான PIN. மீண்டும் முயலவும்.';

  @override
  String tooManyTries(Object seconds) {
    return 'பல முறை தவறு. $seconds விநாடிகள் காத்திருக்கவும்.';
  }

  @override
  String get unlockReason => 'செயலியைத் திறக்கவும்';

  @override
  String get appLockTurnedOn => 'செயலி பூட்டு இயக்கப்பட்டது';

  @override
  String get appLockTurnedOff => 'செயலி பூட்டு நிறுத்தப்பட்டது';

  @override
  String get pinChanged => 'PIN மாற்றப்பட்டது';

  @override
  String get useFingerprint => 'கைரேகை பயன்படுத்து';

  @override
  String get eraseDigit => 'அழி';

  @override
  String get phoneLockNotSetUp =>
      'இந்த போனில் திரைப் பூட்டு அமைக்கப்படவில்லை, எனவே PIN-ஐத் தவிர்க்க முடியாது.';

  @override
  String get itemNumber => 'எண்';

  @override
  String get itemNumberHint => 'எ.கா. 12';

  @override
  String get itemNumberHelper =>
      'இந்தப் பொருளுக்கான கடையின் சொந்த எண் (விருப்பம்)';

  @override
  String get itemNumberSaleHelper =>
      'பொருளில் சேமிக்கப்படும், பில்லில் அச்சிடப்படும்';

  @override
  String itemNoValue(Object number) {
    return 'எண் $number';
  }

  @override
  String get colItemNo => 'எண்';

  @override
  String get purchasePrice => 'வாங்கிய விலை';

  @override
  String purchaseRateValue(Object per, Object price) {
    return '$price $per';
  }

  @override
  String purchaseCostEach(Object per, Object price) {
    return 'அதாவது $per $price';
  }

  @override
  String boughtOnDate(Object date) {
    return '$date அன்று வாங்கியது';
  }

  @override
  String get shopNameTamil => 'கடையின் பெயர் (தமிழில்)';

  @override
  String get shopNameTamilHelper =>
      'விருப்பம். பில்லில் கடையின் பெயருக்குக் கீழே அச்சிடப்படும்';

  @override
  String get costPriceHelper =>
      'ஒன்றுக்கு நீங்கள் கொடுத்த விலை. கொள்முதல் பதியும் வரை விற்பனையின்போது காட்டப்படும்';

  @override
  String get costFromProduct => 'பொருளில் உள்ளிட்ட விலை';
}
