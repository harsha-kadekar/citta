import 'package:flutter/widgets.dart';

import '../models/app_language.dart';
import '../models/quote_model.dart';

/// The one text to show for [quote] when the app is in [appLocale]: the
/// original if it is in the app's language or there is no translation,
/// otherwise the translation. Imported quotes can have a blank original, which
/// is never chosen over a translation.
///
/// Pass `Localizations.localeOf(context)`, which also resolves the "system
/// default" language and rebuilds the caller when the language changes.
String quoteDisplayText(QuoteModel quote, Locale appLocale) {
  // Quotes store their language as an AppLanguage name (e.g. 'sanskrit'), or
  // 'other', which matches no app language.
  final originalCode =
      AppLanguage.values.asNameMap()[quote.originalLanguage]?.code;
  final hasOriginal = quote.originalText.trim().isNotEmpty;
  final hasTranslation = quote.translation.trim().isNotEmpty;
  final showOriginal = hasOriginal &&
      (originalCode == appLocale.languageCode || !hasTranslation);
  return showOriginal ? quote.originalText : quote.translation;
}
