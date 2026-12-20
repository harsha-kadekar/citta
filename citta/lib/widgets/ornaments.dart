import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme_ornament.dart';
import 'ornament_painters.dart';

/// Horizontal room Ilkal's border takes, and how far the content moves away
/// from it. The content moves instead of getting narrower, so a quote never
/// wraps into more lines than it does with a plain palette (issue #195).
const ornamentEdgeWidth = 28.0;
const _edgeShift = 12.0;

/// Equal [horizontal] padding on both sides, moved clear of the border when
/// [ornament] has one.
EdgeInsetsGeometry ornamentPadding(ThemeOrnament? ornament,
    {required double horizontal}) {
  if (ornament?.edge == null) {
    return EdgeInsets.symmetric(horizontal: horizontal);
  }
  return EdgeInsetsDirectional.only(
      start: horizontal + _edgeShift, end: horizontal - _edgeShift);
}

/// Padding that moves a centered app bar title as far as [ornamentPadding]
/// moves the content below it.
EdgeInsetsGeometry ornamentTitlePadding(ThemeOrnament? ornament) =>
    EdgeInsetsDirectional.only(
        start: ornament?.edge == null ? 0 : 2 * _edgeShift);

/// Something drawn only to look at: hidden from screen readers, ignored by
/// taps, and on its own layer so a ticking timer doesn't repaint it.
class OrnamentPaint extends StatelessWidget {
  final CustomPainter painter;

  const OrnamentPaint({super.key, required this.painter});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(painter: painter, size: Size.infinite),
        ),
      ),
    );
  }
}

/// Draws the border along the start edge of [child], a whole screen, when
/// the selected palette has one.
class OrnamentEdge extends StatelessWidget {
  final Widget child;

  const OrnamentEdge({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final edge = context.ornament?.edge;
    if (edge == null) return child;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: ornamentEdgeWidth,
          child: OrnamentPaint(
            key: const ValueKey('ornament-edge'),
            painter: EdgeBorderPainter(
                color: edge, direction: Directionality.of(context)),
          ),
        ),
      ],
    );
  }
}

/// The row of dots at the bottom of Rangoli's red app bar.
class OrnamentHeaderDots extends StatelessWidget {
  final Color color;

  const OrnamentHeaderDots({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    // A larger title would reach the dots.
    if (MediaQuery.textScalerOf(context).scale(22) > 26) {
      return const SizedBox.shrink();
    }
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: SizedBox(
          height: 8,
          child: OrnamentPaint(
            key: const ValueKey('ornament-header'),
            painter: DotRowPainter(color: color),
          ),
        ),
      ),
    );
  }
}

/// The circle that [OrnamentedTopRegion] and [OrnamentedStartArea] draw a
/// ring around.
@immutable
class OrnamentRingTarget {
  /// The size of the square that holds the circle.
  final double extent;

  /// The radius of the circle itself.
  final double radius;

  /// How far out of that square the ring may reach.
  final double maxOverhang;

  /// See [OrnamentRingPainter.dots].
  final bool dots;

  const OrnamentRingTarget({
    required this.extent,
    required this.radius,
    required this.maxOverhang,
    this.dots = false,
  });

  /// The smallest overhang the ring can be drawn with.
  double minOverhang(OrnamentStyle style) =>
      radius + OrnamentRingPainter.minBand(style, radius) - extent / 2;

  @override
  bool operator ==(Object other) =>
      other is OrnamentRingTarget &&
      extent == other.extent &&
      radius == other.radius &&
      maxOverhang == other.maxOverhang &&
      dots == other.dots;

  @override
  int get hashCode => Object.hash(extent, radius, maxOverhang, dots);
}

/// The home screen's area above the timer or the options panel, in a
/// decorated theme. It keeps [content] (the quote card) at the bottom and at
/// its full size, and only then fits decoration into what is left: first the
/// ring around the circle below the region, then the carved band at the top.
/// Either one shrinks, or goes away, when there isn't enough room.
///
/// The ring belongs here, although it reaches past the bottom of the region,
/// because its size depends on how much room [content] leaves.
class OrnamentedTopRegion extends StatelessWidget {
  final ThemeOrnament ornament;
  final OrnamentRingTarget? ring;

  /// The padding around the region, which the carved band covers too.
  final double horizontalPadding;

  /// Empty space at the bottom of [content], which the ring may use.
  final double contentGap;

  final Widget content;

  const OrnamentedTopRegion({
    super.key,
    required this.ornament,
    required this.ring,
    required this.horizontalPadding,
    required this.contentGap,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return CustomMultiChildLayout(
      delegate: _TopRegionDelegate(
        ornament: ornament,
        ring: ring,
        horizontalPadding: horizontalPadding,
        contentGap: contentGap,
      ),
      children: [
        ..._ornamentSlots(ornament, ring),
        LayoutId(id: _Slot.content, child: content),
      ],
    );
  }
}

/// The whole home screen body before a session, in a decorated theme: the
/// quote card near the top, then the Begin button and its [caption].
///
/// The button sits lower than in a plain palette, which splits the free
/// height evenly above and below it. That makes room for the ring between
/// the card and the caption. The area above the button is never lower than
/// in a plain palette, so a long quote is never cut off more (issue #195).
/// The decoration makes way for text as in [OrnamentedTopRegion].
class OrnamentedStartArea extends StatelessWidget {
  final ThemeOrnament ornament;
  final OrnamentRingTarget ring;
  final double horizontalPadding;
  final double contentGap;

  /// The least space between [button] and [caption].
  final double captionGap;

  final Widget content;
  final Widget button;
  final Widget caption;

  const OrnamentedStartArea({
    super.key,
    required this.ornament,
    required this.ring,
    required this.horizontalPadding,
    required this.contentGap,
    required this.captionGap,
    required this.content,
    required this.button,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return CustomMultiChildLayout(
      delegate: _StartAreaDelegate(
        ornament: ornament,
        ring: ring,
        horizontalPadding: horizontalPadding,
        contentGap: contentGap,
        captionGap: captionGap,
      ),
      children: [
        ..._ornamentSlots(ornament, ring),
        LayoutId(id: _Slot.content, child: content),
        LayoutId(id: _Slot.button, child: button),
        LayoutId(id: _Slot.caption, child: caption),
      ],
    );
  }
}

enum _Slot { content, ring, frieze, button, caption }

List<Widget> _ornamentSlots(
    ThemeOrnament ornament, OrnamentRingTarget? target) {
  return [
    if (ornament.style == OrnamentStyle.hoysala)
      LayoutId(
        id: _Slot.frieze,
        child: OrnamentPaint(
          key: const ValueKey('ornament-frieze'),
          painter: FriezePainter(color: ornament.color),
        ),
      ),
    if (target != null)
      LayoutId(
        id: _Slot.ring,
        child: OrnamentPaint(
          key: const ValueKey('ornament-ring'),
          painter: OrnamentRingPainter(
            style: ornament.style,
            color: ornament.color,
            innerRadius: target.radius,
            dots: target.dots,
          ),
        ),
      ),
  ];
}

/// Shared by both home layouts: fits the ring and the band around content.
abstract class _OrnamentDelegate extends MultiChildLayoutDelegate {
  /// The least room between decoration and the content, and what it gets
  /// when there is enough.
  static const _margin = 4.0;
  static const _roomyMargin = 8.0;

  static const _minFriezeHeight = 20.0;

  final ThemeOrnament ornament;
  final OrnamentRingTarget? ring;
  final double horizontalPadding;
  final double contentGap;

  _OrnamentDelegate({
    required this.ornament,
    required this.ring,
    required this.horizontalPadding,
    required this.contentGap,
  });

  /// How far past its padding the ring may reach before it comes too close
  /// to the screen edge, or to the border.
  double get _sideRoom => ornament.edge == null
      ? horizontalPadding - 2
      : math.min(horizontalPadding - _edgeShift,
              horizontalPadding + _edgeShift - ornamentEdgeWidth) -
          2;

  /// Lays out the content in the top [size] of the area, with the ring
  /// around the circle right below it, and the carved band.
  ///
  /// The content goes to the bottom of [size], or [contentTop] from its top
  /// if given and there is room for that.
  void layoutRegion(Size size,
      {double maxOverhang = double.infinity, double? contentTop}) {
    final content = layoutChild(
        _Slot.content,
        BoxConstraints(
            minWidth: size.width,
            maxWidth: size.width,
            maxHeight: size.height));
    final hasContent = content.height > 0;
    final free = size.height - content.height;

    var overhang = 0.0;
    final target = ring;
    if (target != null) {
      overhang = [
        target.maxOverhang,
        maxOverhang,
        free + (hasContent ? contentGap : 0) - _margin,
        size.width / 2 + _sideRoom - target.extent / 2,
      ].reduce(math.min);
      if (overhang < target.minOverhang(ornament.style)) overhang = 0;
      final side = overhang == 0 ? 0.0 : target.extent + 2 * overhang;
      layoutChild(_Slot.ring, BoxConstraints.tight(Size.square(side)));
      positionChild(
          _Slot.ring,
          Offset((size.width - side) / 2,
              size.height + target.extent / 2 - side / 2));
    }

    // Move the content up where the ring needs more than the gap below it.
    final lift = hasContent && overhang > 0
        ? (overhang + _roomyMargin - contentGap).clamp(0.0, free)
        : 0.0;
    final top = math.min(free - lift, contentTop ?? double.infinity);
    positionChild(_Slot.content, Offset(0, top));

    if (hasChild(_Slot.frieze)) {
      final room = (hasContent ? top : free - overhang) - _margin;
      final height = math.min(FriezePainter.height, room);
      final visible = height >= _minFriezeHeight;
      layoutChild(
          _Slot.frieze,
          BoxConstraints.tight(visible
              ? Size(size.width + 2 * horizontalPadding, height)
              : Size.zero));
      positionChild(_Slot.frieze, Offset(-horizontalPadding, 0));
    }
  }

  @override
  bool shouldRelayout(covariant _OrnamentDelegate old) =>
      ornament != old.ornament ||
      ring != old.ring ||
      horizontalPadding != old.horizontalPadding ||
      contentGap != old.contentGap;
}

class _TopRegionDelegate extends _OrnamentDelegate {
  _TopRegionDelegate({
    required super.ornament,
    required super.ring,
    required super.horizontalPadding,
    required super.contentGap,
  });

  @override
  void performLayout(Size size) => layoutRegion(size);
}

class _StartAreaDelegate extends _OrnamentDelegate {
  // On a 390x844 phone these give the spacing of the approved mock-up. On
  // shorter screens the shares take over, and everything moves together.
  static const _extraGap = 42.0;
  static const _extraGapShare = 0.3;
  static const _bottom = 30.0;
  static const _bottomShare = 0.15;
  static const _contentTop = 52.0;

  final double captionGap;

  _StartAreaDelegate({
    required super.ornament,
    required super.ring,
    required super.horizontalPadding,
    required super.contentGap,
    required this.captionGap,
  });

  @override
  void performLayout(Size size) {
    final loose = BoxConstraints(maxWidth: size.width);
    final button = layoutChild(_Slot.button, loose);
    final caption = layoutChild(_Slot.caption, loose);

    // A plain palette has half of the free height above the button. The two
    // shares add up to less than the other half, so there is always more.
    final half = math.max(
        0.0, (size.height - button.height - captionGap - caption.height) / 2);
    final gap = captionGap + math.min(_extraGap, half * _extraGapShare);
    final bottom = math.min(_bottom, half * _bottomShare);
    final top = math.max(
        0.0, size.height - button.height - gap - caption.height - bottom);

    layoutRegion(
      Size(size.width, top),
      maxOverhang: gap - _OrnamentDelegate._margin,
      contentTop: _contentTop,
    );
    positionChild(
        _Slot.button, Offset((size.width - button.width) / 2, top));
    positionChild(
        _Slot.caption,
        Offset((size.width - caption.width) / 2, top + button.height + gap));
  }

  @override
  bool shouldRelayout(covariant _StartAreaDelegate old) =>
      super.shouldRelayout(old) || captionGap != old.captionGap;
}
