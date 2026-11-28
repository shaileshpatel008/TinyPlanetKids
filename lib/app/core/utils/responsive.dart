import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Scales the landscape design (844 x 390 phone) to any phone or tablet.
///
/// `R.update` is called from the app builder on every layout change, so
/// `12.r` always means "12 design pixels" on the current screen.
class R {
  R._();

  static const Size design = Size(844, 390);
  static double _scale = 1;
  static Size _size = design;
  static bool _tablet = false;

  static void update(MediaQueryData mq) {
    _size = mq.size;
    final w = _size.width - mq.padding.horizontal;
    final h = _size.height - mq.padding.vertical;
    _tablet = _size.shortestSide >= 600;
    final raw = math.min(w / design.width, h / design.height);
    _scale = raw.clamp(0.72, 1.75).toDouble();
  }

  static double get scale => _scale;
  static Size get size => _size;
  static bool get isTablet => _tablet;
  static double s(num v) => v * _scale;
}

extension ResponsiveNum on num {
  /// Design pixels scaled to the current screen.
  double get r => R.s(this);
}
