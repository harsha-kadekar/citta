import 'package:flutter/material.dart';
import '../models/quote_model.dart';
import '../theme/adaptive_colors.dart';
import '../theme/theme_ornament.dart';
import '../utils/quote_display.dart';

class QuoteCard extends StatelessWidget {
  final QuoteModel quote;

  const QuoteCard({super.key, required this.quote});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final adaptiveColors = context.adaptiveColors;
    final ornament = context.ornament;
    final radius = BorderRadius.circular(switch (ornament?.style) {
      null => 12,
      OrnamentStyle.rangoli => 14,
      OrnamentStyle.hoysala || OrnamentStyle.ilkal => 4,
    });

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: radius,
        boxShadow: ornament != null
            ? null
            : [
                BoxShadow(
                  color: adaptiveColors.cardShadow,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      // In the foreground, where the border doesn't take room from the text.
      foregroundDecoration: ornament == null
          ? null
          : BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            quoteDisplayText(quote, Localizations.localeOf(context)),
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: adaptiveColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          if (quote.reference.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '— ${quote.reference}',
              style: TextStyle(
                fontSize: 11,
                color: adaptiveColors.textHint,
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
