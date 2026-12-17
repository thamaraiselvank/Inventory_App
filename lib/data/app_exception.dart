import '../l10n/l10n.dart';

/// Builds a message in the user's language.
typedef LocalizedText = String Function(AppLocalizations l);

/// A business-rule error with a message that can be shown to the user.
///
/// The message is built when shown, so it follows the language chosen in
/// Settings; [message] gives the English text.
class AppException implements Exception {
  const AppException(this.text);

  final LocalizedText text;

  String get message => text(english);

  @override
  String toString() => message;
}
