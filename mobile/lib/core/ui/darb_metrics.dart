import 'package:material_ui/material_ui.dart';

/// Spacing scale from the Sanctuary spec. Page gutter is [pageGutter].
///
/// Usage: `Padding(padding: EdgeInsets.all(DarbSpace.md))`
abstract final class DarbSpace {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Horizontal inset for page content.
  static const double pageGutter = 20;
}

/// Corner radii from the Sanctuary spec.
///
/// Usage: `BorderRadius.circular(DarbRadius.card)`
abstract final class DarbRadius {
  static const double control = 14;
  static const double card = 20;
  static const double sheet = 28;
  static const double pill = 999;
}

/// Motion durations and easing. Honour reduced motion via [of].
///
/// Usage: `AnimatedOpacity(duration: DarbMotion.of(context, DarbMotion.normal))`
abstract final class DarbMotion {
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration normal = Duration(milliseconds: 260);
  static const Duration slow = Duration(milliseconds: 520);
  static const Curve curve = Curves.easeOutCubic;

  /// Returns [Duration.zero] when the platform has animations disabled.
  static Duration of(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}
