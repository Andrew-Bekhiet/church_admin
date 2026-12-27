import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../contrast_ratio.dart';

void main() {
  for (final isDark in [false, true]) {
    test('a primary-container button label stays readable '
        '${isDark ? 'in the dark theme' : 'in the light theme'}', () {
      final style = ThemingService.getDefault(
        isDarkOverride: isDark,
        greatFeastThemeOverride: false,
      ).primaryContainerFilledButtonStyle;
      final label = style.foregroundColor?.resolve({}) ?? Colors.transparent;
      final background =
          style.backgroundColor?.resolve({}) ?? Colors.transparent;

      expect(
        label.contrastAgainst(background),
        greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
      );
    });
  }
}
