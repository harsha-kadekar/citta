import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:citta/l10n/app_localizations.dart';
import '../models/quote_model.dart';
import '../theme/adaptive_colors.dart';
import '../theme/status_bar_style.dart';
import '../theme/theme_ornament.dart';
import '../utils/quote_display.dart';
import '../widgets/ornament_painters.dart';
import '../widgets/ornaments.dart';

class SplashScreen extends StatelessWidget {
  final QuoteModel? quote;
  final String? userName;
  final VoidCallback onDismiss;

  const SplashScreen({
    super.key,
    required this.quote,
    required this.onDismiss,
    this.userName,
  });

  @override
  Widget build(BuildContext context) {
    final ornament = context.ornament;
    if (ornament != null) {
      return _OrnamentedSplash(
        ornament: ornament,
        quote: quote,
        userName: userName,
        onDismiss: onDismiss,
      );
    }
    final colorScheme = Theme.of(context).colorScheme;
    final onBg = colorScheme.onSurface;
    final l10n = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: onDismiss,
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 32),
                // Namaskara greeting
                Text(
                  userName != null
                      ? l10n.splashGreetingWithName(userName!)
                      : l10n.splashGreeting,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: onBg.withValues(alpha: 0.6),
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 16),
                // App name
                Text(
                  'Citta',
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.w300,
                    color: onBg.withValues(alpha: 0.9),
                    letterSpacing: 8,
                  ),
                ),
                const SizedBox(height: 48),
                if (quote != null) ...[
                  Text(
                    quoteDisplayText(quote!, Localizations.localeOf(context)),
                    style: TextStyle(
                      fontSize: 18,
                      height: 1.8,
                      color: onBg.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  // Source
                  Text(
                    '— ${quote!.reference}',
                    style: TextStyle(
                      fontSize: 12,
                      color: onBg.withValues(alpha: 0.5),
                      letterSpacing: 1,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 32),
                // Tap to dismiss hint
                Text(
                  l10n.splashTapToBegin,
                  style: TextStyle(
                    fontSize: 12,
                    color: onBg.withValues(alpha: 0.3),
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The opening screen of a decorated theme. The text is the same as without
/// decoration, and the drawing only gets the height the text leaves free: it
/// shrinks, then goes away, before any text is pushed off the screen.
class _OrnamentedSplash extends StatelessWidget {
  static const _horizontalPadding = 32.0;
  static const _titleSize = 42.0;
  static const _titleSpacing = 8.0;
  static const _maxDrawing = 250.0;

  final ThemeOrnament ornament;
  final QuoteModel? quote;
  final String? userName;
  final VoidCallback onDismiss;

  const _OrnamentedSplash({
    required this.ornament,
    required this.quote,
    required this.userName,
    required this.onDismiss,
  });

  /// The radius the "Citta" title fits into at the user's text size.
  double _titleRadius(BuildContext context) {
    final fontSize = MediaQuery.textScalerOf(context).scale(_titleSize);
    return Offset((fontSize * 2.1 + 5 * _titleSpacing) / 2, fontSize / 2)
        .distance;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.adaptiveColors;
    final header = ornament.header;
    final text = header == null ? colors.textPrimary : ornament.onHeader;
    final muted =
        header == null ? colors.textSecondary : ornament.onHeaderMuted;

    final title = Text(
      'Citta',
      style: TextStyle(
        fontSize: _titleSize,
        fontWeight: FontWeight.w300,
        color: text,
        letterSpacing: _titleSpacing,
      ),
    );
    // Rangoli's drawing is a full pattern, so the title goes below it
    // instead of inside.
    final titleInside = ornament.style != OrnamentStyle.rangoli;
    final drawing = OrnamentPaint(
      key: const ValueKey('ornament-ring'),
      painter: OpeningOrnamentPainter(
        style: ornament.style,
        color: header == null ? ornament.color : ornament.onHeader,
        clearRadius: titleInside ? _titleRadius(context) : 0,
      ),
    );

    final screen = Scaffold(
      backgroundColor: header,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: viewport.maxHeight),
              // Sizes the column to the screen, or to its text if that is
              // taller. The drawing counts as 0 high, so it only fills what
              // is left over.
              child: IntrinsicHeight(
                child: Stack(
                  fit: StackFit.passthrough,
                  children: [
                    ..._bands(),
                    Padding(
                      padding: ornamentPadding(ornament,
                          horizontal: _horizontalPadding),
                      child: Column(
                        children: [
                          const SizedBox(height: 80),
                          Text(
                            userName != null
                                ? l10n.splashGreetingWithName(userName!)
                                : l10n.splashGreeting,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: muted,
                              letterSpacing: 1,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                const SizedBox(height: 16),
                                Flexible(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                        maxHeight: _maxDrawing),
                                    child: titleInside
                                        ? Stack(
                                            fit: StackFit.expand,
                                            children: [
                                              Positioned.fill(child: drawing),
                                              // Balances the spacing after
                                              // the last letter.
                                              Transform.translate(
                                                offset: const Offset(
                                                    _titleSpacing / 2, 0),
                                                child: Center(child: title),
                                              ),
                                            ],
                                          )
                                        : drawing,
                                  ),
                                ),
                                if (!titleInside) ...[
                                  const SizedBox(height: 16),
                                  title,
                                ],
                                const SizedBox(height: 24),
                                if (quote != null) ...[
                                  Text(
                                    quoteDisplayText(
                                        quote!, Localizations.localeOf(context)),
                                    style: TextStyle(
                                      fontSize: 18,
                                      height: 1.8,
                                      color: text,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    '— ${quote!.reference}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: muted,
                                      letterSpacing: 1,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                                const SizedBox(height: 32),
                              ],
                            ),
                          ),
                          Text(
                            l10n.splashTapToBegin,
                            style: TextStyle(
                              fontSize: 12,
                              color: muted,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 64),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return GestureDetector(
      onTap: onDismiss,
      child: OrnamentEdge(
        child: header == null
            ? screen
            : AnnotatedRegion<SystemUiOverlayStyle>(
                value: statusBarStyleOver(header),
                child: screen,
              ),
      ),
    );
  }

  /// Full-width bands in the empty space above and below the text, which
  /// they scroll with.
  List<Widget> _bands() {
    const key = ValueKey('ornament-opening-band');
    final dots = DotRowPainter(color: ornament.onHeader);
    return switch (ornament.style) {
      OrnamentStyle.hoysala => [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: FriezePainter.height,
            child: OrnamentPaint(
                key: key, painter: FriezePainter(color: ornament.color)),
          ),
        ],
      OrnamentStyle.rangoli => [
          for (final top in [true, false])
            Positioned(
              left: 0,
              right: 0,
              top: top ? 36 : null,
              bottom: top ? null : 28,
              height: 8,
              child: OrnamentPaint(key: key, painter: dots),
            ),
        ],
      OrnamentStyle.ilkal => const [],
    };
  }
}
