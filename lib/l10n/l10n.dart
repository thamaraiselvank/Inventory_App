import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

/// The languages the app can be shown in.
const supportedLanguages = [Locale('en'), Locale('ta')];

/// English strings, for code that has no [BuildContext] (logs, tests).
final AppLocalizations english = lookupAppLocalizations(const Locale('en'));

extension L10nContext on BuildContext {
  /// UI strings in the language chosen in Settings.
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Labels for values that are stored in English in the database.
extension L10nLabels on AppLocalizations {
  /// Short unit after a number: "20 pcs", "2.5 kg".
  String unitShort(StockUnit u) => switch (u) {
    StockUnit.piece => unitPcs,
    StockUnit.set => unitSets,
    StockUnit.dozen => unitDozen,
    StockUnit.kg => unitKg,
  };

  /// Unit name for pickers: "Piece", "Kilogram".
  String unitName(StockUnit u) => switch (u) {
    StockUnit.piece => unitPieceName,
    StockUnit.set => unitSetName,
    StockUnit.dozen => unitDozenName,
    StockUnit.kg => unitKgName,
  };

  /// Singular unit after a slash: "₹180 / piece".
  String unitOne(StockUnit u) => switch (u) {
    StockUnit.piece => unitOnePiece,
    StockUnit.set => unitOneSet,
    StockUnit.dozen => unitOneDozen,
    StockUnit.kg => unitKg,
  };

  /// Price suffix: "per piece", "per kg".
  String perUnit(StockUnit u) => switch (u) {
    StockUnit.piece => perPiece,
    StockUnit.set => perSet,
    StockUnit.dozen => perDozen,
    StockUnit.kg => perKg,
  };

  /// "20 pcs".
  String qtyWithUnit(String qty, StockUnit u) => '$qty ${unitShort(u)}';

  /// Adjustment reasons are stored in English (see [Adjustment.reasons]);
  /// anything else the user typed is shown as is.
  String adjustmentReason(String stored) => switch (stored) {
    'Damaged' => reasonDamaged,
    'Lost / missing' => reasonLost,
    'Customer return' => reasonReturn,
    'Count correction' => reasonCount,
    'Other' => reasonOther,
    _ => stored,
  };
}
