import 'dart:math';
import 'dart:ui';

import 'package:church_admin/src/core/graphql/scalars/color.dart';
import 'package:church_admin/src/core/utils/color_argb_value.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final random = Random();
  test(
    'colorFromInt',
    () {
      final color = Color(random.nextInt(0xffffffff));
      expect(colorFromInt(color.toARGB32()), color);

      expect(colorFromInt(null), null);
    },
  );

  test(
    'colorToInt',
    () {
      final color = Color(random.nextInt(0xffffffff));
      expect(colorToInt(color), color.toARGB32());

      expect(colorToInt(null), null);
    },
  );
}
