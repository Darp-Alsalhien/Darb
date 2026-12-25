import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';
import 'darb_metrics.dart';
import 'darb_status.dart';
import 'darb_text_metrics.dart';

/// Inset grouped surface with hairline dividers between [children].
///
/// Usage: `DarbGroup(title: l10n.sectionDetails, children: tiles)`
class DarbGroup extends StatelessWidget {
  const DarbGroup({
    required this.children,
    this.title,
    this.trailing,
    super.key,
  });

  final String? title;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final radius = BorderRadius.circular(
      tokens.radius >= DarbRadius.card ? DarbRadius.card : tokens.radius,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          DarbSectionHeader(
            title: title!,
            trailing: trailing,
            dense: true,
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: tokens.shadow.a == 0
                ? null
                : [
                    BoxShadow(
                      color: tokens.shadow,
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Material(
            color: tokens.surface,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  children[i],
                  if (i < children.length - 1)
                    Divider(
                      height: 1,
                      indent: DarbSpace.md,
                      endIndent: DarbSpace.md,
                      color: tokens.surfaceBorder,
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Title row for a group or list. Marked as a header for screen readers.
///
/// Usage: `DarbSectionHeader(title: l10n.sectionSchedule, caption: '…')`
class DarbSectionHeader extends StatelessWidget {
  const DarbSectionHeader({
    required this.title,
    this.caption,
    this.trailing,
    this.dense = false,
    super.key,
  });

  final String title;
  final String? caption;
  final Widget? trailing;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          bottom: dense ? DarbSpace.xs : DarbSpace.md,
          top: DarbSpace.xs,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  if (caption != null) ...[
                    const SizedBox(height: DarbSpace.xxs),
                    Text(
                      caption!,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: tokens.muted),
                    ),
                  ],
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// One row in a [DarbGroup]. Text wraps; the whole row is one semantics node.
///
/// Usage: `DarbTile(title: name, subtitle: role, onTap: open, chevron: true)`
class DarbTile extends StatelessWidget {
  const DarbTile({
    required this.title,
    this.leading,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.chevron = false,
    this.destructive = false,
    super.key,
  });

  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool chevron;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final theme = Theme.of(context);
    final titleColor = destructive ? tokens.danger : tokens.ink;
    final titleStyle = theme.textTheme.titleSmall?.copyWith(color: titleColor);
    final wordWidth = darbLongestWordWidth(
      text: title,
      style: titleStyle ?? const TextStyle(),
      direction: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    );
    final text = MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: titleStyle),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(color: tokens.muted),
            ),
          ],
        ],
      ),
    );
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          DarbSpace.md,
          DarbSpace.sm,
          DarbSpace.md,
          DarbSpace.sm,
        ),
        child: _DarbTileLayout(
          wordWidth: wordWidth,
          leading: leading,
          text: text,
          trailing: trailing,
          chevron: chevron
              ? ExcludeSemantics(
                  child: Icon(
                    Icons.chevron_right,
                    color: tokens.muted,
                    size: 22,
                  ),
                )
              : null,
        ),
      ),
    );

    if (onTap == null) return row;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: row,
      ),
    );
  }
}

enum _DarbTileSlot { leading, text, trailing, chevron }

class _DarbTileLayout
    extends SlottedMultiChildRenderObjectWidget<_DarbTileSlot, RenderBox> {
  const _DarbTileLayout({
    required this.wordWidth,
    required this.text,
    this.leading,
    this.trailing,
    this.chevron,
  });

  final double wordWidth;
  final Widget? leading;
  final Widget text;
  final Widget? trailing;
  final Widget? chevron;

  @override
  Iterable<_DarbTileSlot> get slots => _DarbTileSlot.values;

  @override
  Widget? childForSlot(_DarbTileSlot slot) => switch (slot) {
        _DarbTileSlot.leading => leading,
        _DarbTileSlot.text => text,
        _DarbTileSlot.trailing => trailing,
        _DarbTileSlot.chevron => chevron,
      };

  @override
  _DarbTileElement createElement() => _DarbTileElement(this);

  @override
  _RenderDarbTile createRenderObject(BuildContext context) => _RenderDarbTile(
        wordWidth,
        Directionality.of(context),
      );

  @override
  void updateRenderObject(BuildContext context, _RenderDarbTile renderObject) {
    renderObject
      ..wordWidth = wordWidth
      ..textDirection = Directionality.of(context);
  }
}

class _DarbTileElement
    extends SlottedRenderObjectElement<_DarbTileSlot, RenderBox> {
  _DarbTileElement(_DarbTileLayout super.widget);

  @override
  void debugVisitOnstageChildren(ElementVisitor visitor) {
    final chevronVisible = (renderObject as _RenderDarbTile).showChevron;
    visitChildren((child) {
      if (child.slot == _DarbTileSlot.chevron && !chevronVisible) return;
      visitor(child);
    });
  }
}

class _DarbTileMetrics {
  const _DarbTileMetrics({
    required this.leadingSize,
    required this.trailingSize,
    required this.chevronSize,
    required this.textSize,
    required this.textWidth,
    required this.showChevron,
    required this.leadingAbove,
    required this.width,
    required this.height,
    required this.rowHeight,
  });

  final Size? leadingSize;
  final Size? trailingSize;
  final Size? chevronSize;
  final Size textSize;
  final double textWidth;
  final bool showChevron;
  final bool leadingAbove;
  final double width;
  final double height;
  final double rowHeight;
}

class _RenderDarbTile extends RenderBox
    with SlottedContainerRenderObjectMixin<_DarbTileSlot, RenderBox> {
  _RenderDarbTile(this._wordWidth, this._textDirection);

  double _wordWidth;
  set wordWidth(double value) {
    if (value == _wordWidth) return;
    _wordWidth = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  bool _showChevron = false;
  bool get showChevron => _showChevron;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! BoxParentData) {
      child.parentData = BoxParentData();
    }
  }

  @override
  Iterable<RenderBox> get children sync* {
    for (final slot in _DarbTileSlot.values) {
      final child = childForSlot(slot);
      if (child != null) yield child;
    }
  }

  _DarbTileMetrics _computeMetrics(
    BoxConstraints constraints, {
    required Size Function(RenderBox child, BoxConstraints constraints) measure,
  }) {
    final width = constraints.maxWidth;
    final leading = childForSlot(_DarbTileSlot.leading);
    final text = childForSlot(_DarbTileSlot.text)!;
    final trailing = childForSlot(_DarbTileSlot.trailing);
    final chevron = childForSlot(_DarbTileSlot.chevron);

    final leadingSize = leading == null
        ? null
        : measure(leading, BoxConstraints(maxHeight: constraints.maxHeight));
    final trailingSize = trailing == null
        ? null
        : measure(
            trailing,
            BoxConstraints(
              maxWidth: width * 0.45,
              maxHeight: constraints.maxHeight,
            ),
          );
    final chevronSize = chevron == null
        ? null
        : measure(chevron, BoxConstraints(maxHeight: constraints.maxHeight));

    final leadingSpace =
        leadingSize == null ? 0.0 : leadingSize.width + DarbSpace.sm;
    final trailingSpace =
        trailingSize == null ? 0.0 : DarbSpace.xs + trailingSize.width;
    final chevronWidth = chevronSize?.width ?? 0.0;
    final roomWithChevron = width - leadingSpace - trailingSpace - chevronWidth;
    final roomWithoutChevron = width - leadingSpace - trailingSpace;
    final showChevron = chevronSize != null && _wordWidth <= roomWithChevron;
    final leadingAbove = !showChevron &&
        leadingSize != null &&
        _wordWidth > roomWithoutChevron;

    if (leadingAbove) {
      final textWidth = math.max(0.0, width - trailingSpace);
      final textSize = measure(
        text,
        BoxConstraints(
          minWidth: textWidth,
          maxWidth: textWidth,
          maxHeight: double.infinity,
        ),
      );
      final rowHeight = math.max(
        textSize.height,
        trailingSize?.height ?? 0.0,
      );
      return _DarbTileMetrics(
        leadingSize: leadingSize,
        trailingSize: trailingSize,
        chevronSize: chevronSize,
        textSize: textSize,
        textWidth: textWidth,
        showChevron: false,
        leadingAbove: true,
        width: constraints.constrainWidth(width),
        height: constraints.constrainHeight(
          leadingSize.height + DarbSpace.xs + rowHeight,
        ),
        rowHeight: rowHeight,
      );
    }

    final textWidth = math.max(
      0.0,
      width - leadingSpace - trailingSpace - (showChevron ? chevronWidth : 0.0),
    );
    final textSize = measure(
      text,
      BoxConstraints(
        minWidth: textWidth,
        maxWidth: textWidth,
        maxHeight: constraints.maxHeight,
      ),
    );
    var maxHeight = textSize.height;
    if (leadingSize != null && leadingSize.height > maxHeight) {
      maxHeight = leadingSize.height;
    }
    if (trailingSize != null && trailingSize.height > maxHeight) {
      maxHeight = trailingSize.height;
    }
    if (showChevron && chevronSize.height > maxHeight) {
      maxHeight = chevronSize.height;
    }
    return _DarbTileMetrics(
      leadingSize: leadingSize,
      trailingSize: trailingSize,
      chevronSize: chevronSize,
      textSize: textSize,
      textWidth: textWidth,
      showChevron: showChevron,
      leadingAbove: false,
      width: constraints.constrainWidth(width),
      height: constraints.constrainHeight(maxHeight),
      rowHeight: 0,
    );
  }

  @override
  void performLayout() {
    final constraints = this.constraints;
    final metrics = _computeMetrics(
      constraints,
      measure: (child, childConstraints) {
        child.layout(childConstraints, parentUsesSize: true);
        return child.size;
      },
    );
    _showChevron = metrics.showChevron;
    size = Size(metrics.width, metrics.height);
    _positionChildren(metrics);
  }

  void _positionChildren(_DarbTileMetrics metrics) {
    final leading = childForSlot(_DarbTileSlot.leading);
    final text = childForSlot(_DarbTileSlot.text)!;
    final trailing = childForSlot(_DarbTileSlot.trailing);
    final chevron = childForSlot(_DarbTileSlot.chevron);
    final leadingSize = metrics.leadingSize;
    final trailingSize = metrics.trailingSize;
    final chevronSize = metrics.chevronSize;
    final textSize = metrics.textSize;

    void place(RenderBox? child, Offset offset) {
      if (child == null) return;
      (child.parentData! as BoxParentData).offset = offset;
    }

    if (metrics.leadingAbove) {
      place(
        leading,
        Offset(
          _textDirection == TextDirection.ltr
              ? 0
              : size.width - leadingSize!.width,
          0,
        ),
      );
      final rowTop = leadingSize!.height + DarbSpace.xs;
      final textY = rowTop + (metrics.rowHeight - textSize.height) / 2;
      final trailingHeight = trailingSize?.height ?? 0;
      final trailingY = rowTop + (metrics.rowHeight - trailingHeight) / 2;
      if (_textDirection == TextDirection.ltr) {
        place(text, Offset(0, textY));
        place(
          trailing,
          Offset(metrics.textWidth + DarbSpace.xs, trailingY),
        );
      } else {
        place(text, Offset(size.width - metrics.textWidth, textY));
        place(trailing, Offset(0, trailingY));
      }
      place(chevron, Offset.zero);
      return;
    }

    final height = size.height;
    double centeredY(double childHeight) => (height - childHeight) / 2;

    if (_textDirection == TextDirection.ltr) {
      var x = 0.0;
      if (leading != null && leadingSize != null) {
        place(leading, Offset(x, centeredY(leadingSize.height)));
        x += leadingSize.width + DarbSpace.sm;
      }
      place(text, Offset(x, centeredY(textSize.height)));
      x += metrics.textWidth;
      if (trailing != null && trailingSize != null) {
        x += DarbSpace.xs;
        place(trailing, Offset(x, centeredY(trailingSize.height)));
        x += trailingSize.width;
      }
      if (metrics.showChevron && chevron != null && chevronSize != null) {
        place(chevron, Offset(x, centeredY(chevronSize.height)));
      } else {
        place(chevron, Offset.zero);
      }
    } else {
      var x = size.width;
      if (leading != null && leadingSize != null) {
        x -= leadingSize.width;
        place(leading, Offset(x, centeredY(leadingSize.height)));
        x -= DarbSpace.sm;
      }
      x -= metrics.textWidth;
      place(text, Offset(x, centeredY(textSize.height)));
      if (trailing != null && trailingSize != null) {
        x -= DarbSpace.xs;
        x -= trailingSize.width;
        place(trailing, Offset(x, centeredY(trailingSize.height)));
      }
      if (metrics.showChevron && chevron != null && chevronSize != null) {
        x -= chevronSize.width;
        place(chevron, Offset(x, centeredY(chevronSize.height)));
      } else {
        place(chevron, Offset.zero);
      }
    }
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final metrics = _computeMetrics(
      constraints,
      measure: (child, childConstraints) =>
          child.getDryLayout(childConstraints),
    );
    return Size(metrics.width, metrics.height);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final chevron = childForSlot(_DarbTileSlot.chevron);
    for (final child in children) {
      if (child == chevron && !_showChevron) continue;
      final parentData = child.parentData! as BoxParentData;
      context.paintChild(child, offset + parentData.offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final ordered = children.toList(growable: false);
    final chevron = childForSlot(_DarbTileSlot.chevron);
    for (var i = ordered.length - 1; i >= 0; i--) {
      final child = ordered[i];
      if (child == chevron && !_showChevron) continue;
      final parentData = child.parentData! as BoxParentData;
      final isHit = result.addWithPaintOffset(
        offset: parentData.offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (isHit) return true;
    }
    return false;
  }

  double _intrinsicWidth(double height, {required bool max}) {
    var width = 0.0;
    final leading = childForSlot(_DarbTileSlot.leading);
    if (leading != null) {
      width += (max
              ? leading.getMaxIntrinsicWidth(height)
              : leading.getMinIntrinsicWidth(height)) +
          DarbSpace.sm;
    }
    final text = childForSlot(_DarbTileSlot.text)!;
    width +=
        max ? text.getMaxIntrinsicWidth(height) : text.getMinIntrinsicWidth(height);
    final trailing = childForSlot(_DarbTileSlot.trailing);
    if (trailing != null) {
      width += DarbSpace.xs +
          (max
              ? trailing.getMaxIntrinsicWidth(height)
              : trailing.getMinIntrinsicWidth(height));
    }
    final chevron = childForSlot(_DarbTileSlot.chevron);
    if (chevron != null) {
      width += max
          ? chevron.getMaxIntrinsicWidth(height)
          : chevron.getMinIntrinsicWidth(height);
    }
    return width;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _intrinsicWidth(height, max: false);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _intrinsicWidth(height, max: true);

  double _intrinsicHeight(double width, {required bool max}) {
    final leading = childForSlot(_DarbTileSlot.leading);
    final text = childForSlot(_DarbTileSlot.text)!;
    final trailing = childForSlot(_DarbTileSlot.trailing);
    final chevron = childForSlot(_DarbTileSlot.chevron);
    final leadingWidth = leading?.getMaxIntrinsicWidth(double.infinity) ?? 0.0;
    final trailingWidth = trailing == null
        ? 0.0
        : math.min(
            trailing.getMaxIntrinsicWidth(double.infinity),
            width.isFinite ? width * 0.45 : double.infinity,
          );
    final chevronWidth = chevron?.getMaxIntrinsicWidth(double.infinity) ?? 0.0;
    final leadingSpace =
        leading == null ? 0.0 : leadingWidth + DarbSpace.sm;
    final trailingSpace =
        trailing == null ? 0.0 : DarbSpace.xs + trailingWidth;
    final roomWithChevron =
        width - leadingSpace - trailingSpace - chevronWidth;
    final roomWithoutChevron = width - leadingSpace - trailingSpace;
    final showChevron =
        chevron != null && (width.isInfinite || _wordWidth <= roomWithChevron);
    final leadingAbove = !showChevron &&
        leading != null &&
        width.isFinite &&
        _wordWidth > roomWithoutChevron;
    double heightOf(RenderBox? child, double childWidth) {
      if (child == null) return 0.0;
      return max
          ? child.getMaxIntrinsicHeight(childWidth)
          : child.getMinIntrinsicHeight(childWidth);
    }

    final trailingHeight = heightOf(trailing, trailingWidth);
    if (leadingAbove) {
      final textWidth = math.max(0.0, width - trailingSpace);
      final textHeight = heightOf(text, textWidth);
      final rowHeight = math.max(textHeight, trailingHeight);
      final leadingHeight = heightOf(
        leading,
        width.isFinite ? width : double.infinity,
      );
      return leadingHeight + DarbSpace.xs + rowHeight;
    }
    final textWidth = math.max(
      0.0,
      width - leadingSpace - trailingSpace - (showChevron ? chevronWidth : 0.0),
    );
    final textHeight = heightOf(text, textWidth);
    final leadingHeight = heightOf(leading, double.infinity);
    final chevronHeight = heightOf(chevron, double.infinity);
    var height = textHeight;
    if (leadingHeight > height) height = leadingHeight;
    if (trailingHeight > height) height = trailingHeight;
    if (showChevron && chevronHeight > height) height = chevronHeight;
    return height;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _intrinsicHeight(width, max: false);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _intrinsicHeight(width, max: true);
}

/// Standard leading badge for a [DarbTile].
///
/// Usage: `DarbIconBadge(icon: Icons.menu_book_outlined, tone: StatusTone.info)`
class DarbIconBadge extends StatelessWidget {
  const DarbIconBadge({
    required this.icon,
    this.tone,
    super.key,
  });

  final IconData icon;
  final StatusTone? tone;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final colors = toneColors(tokens, tone ?? StatusTone.neutral);
    return ExcludeSemantics(
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(DarbRadius.control),
        ),
        child: Icon(icon, size: 20, color: colors.foreground),
      ),
    );
  }
}
