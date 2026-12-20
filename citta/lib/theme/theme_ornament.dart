import 'package:flutter/material.dart';

/// The decoration a palette can come with, each inspired by art from
/// Karnataka (issue #197).
enum OrnamentStyle {
  /// Star-shaped temple platforms and a carved band.
  hoysala,

  /// Red earth, rows of white dots and petals.
  rangoli,

  /// A crimson sari border with stepped temple towers.
  ilkal,
}

/// The decoration of the selected palette. [AppTheme] installs it as a theme
/// extension for the decorated palettes only. Read it with
/// `context.ornament`, which is null under a plain palette.
@immutable
class ThemeOrnament extends ThemeExtension<ThemeOrnament> {
  final OrnamentStyle style;

  /// The line work: stars, petals, towers and the carved band.
  final Color color;

  /// Fills the home screen's app bar and the whole opening screen, with
  /// [onHeader] and [onHeaderMuted] text on it. Null to use the palette's
  /// own background and text colors.
  final Color? header;

  final Color onHeader;
  final Color onHeaderMuted;

  /// Fills the border along the start edge. Null for no border.
  final Color? edge;

  const ThemeOrnament({
    required this.style,
    required this.color,
    this.header,
    this.onHeader = Colors.white,
    this.onHeaderMuted = const Color(0xFFF6DFD9),
    this.edge,
  });

  @override
  ThemeOrnament copyWith({
    OrnamentStyle? style,
    Color? color,
    Color? header,
    Color? onHeader,
    Color? onHeaderMuted,
    Color? edge,
  }) {
    return ThemeOrnament(
      style: style ?? this.style,
      color: color ?? this.color,
      header: header ?? this.header,
      onHeader: onHeader ?? this.onHeader,
      onHeaderMuted: onHeaderMuted ?? this.onHeaderMuted,
      edge: edge ?? this.edge,
    );
  }

  /// Colors blend between the light and dark version of one style. Between
  /// two styles there is nothing sensible to blend, so it switches halfway.
  @override
  ThemeOrnament lerp(covariant ThemeOrnament? other, double t) {
    if (other == null) return this;
    if (other.style != style) return t < 0.5 ? this : other;
    return ThemeOrnament(
      style: style,
      color: Color.lerp(color, other.color, t)!,
      header: Color.lerp(header, other.header, t),
      onHeader: Color.lerp(onHeader, other.onHeader, t)!,
      onHeaderMuted: Color.lerp(onHeaderMuted, other.onHeaderMuted, t)!,
      edge: Color.lerp(edge, other.edge, t),
    );
  }

  // Compared by value, for the same reason as [AdaptiveColors].
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ThemeOrnament &&
          style == other.style &&
          color == other.color &&
          header == other.header &&
          onHeader == other.onHeader &&
          onHeaderMuted == other.onHeaderMuted &&
          edge == other.edge;

  @override
  int get hashCode =>
      Object.hash(style, color, header, onHeader, onHeaderMuted, edge);
}

extension ThemeOrnamentExtension on BuildContext {
  /// The selected palette's decoration, or null for a plain palette.
  ThemeOrnament? get ornament => Theme.of(this).extension<ThemeOrnament>();
}
