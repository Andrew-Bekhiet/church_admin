import 'dart:math';

import 'package:material_ui/material_ui.dart';

extension ContrastRatio on Color {
  static const double readableTextRatio = 4.5;
  static const double distinguishableGraphicRatio = 3;

  double contrastAgainst(Color other) {
    final luminances = [computeLuminance(), other.computeLuminance()];

    return (luminances.reduce(max) + 0.05) / (luminances.reduce(min) + 0.05);
  }
}
