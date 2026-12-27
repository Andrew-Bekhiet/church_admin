import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/shared/message_bubble.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../contrast_ratio.dart';
import '../../../../../material_ui_test_app.dart';

void main() {
  const bubbleKey = ValueKey(#bubble);
  const textKey = ValueKey(#text);

  for (final isDark in [false, true]) {
    for (final isDimmed in [false, true]) {
      testWidgets('a ${isDimmed ? 'dimmed' : 'plain'} bubble keeps its text '
          'readable ${isDark ? 'in the dark theme' : 'in the light theme'}', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialUiTestApp(
            theme: ThemingService.getDefault(
              isDarkOverride: isDark,
              greatFeastThemeOverride: false,
            ),
            child: MessageBubble(
              key: bubbleKey,
              isDimmed: isDimmed,
              child: const Text('كل سنة وانت طيب', key: textKey),
            ),
          ),
        );

        final background = switch (tester
            .widget<DecoratedBox>(
              find
                  .descendant(
                    of: find.byKey(bubbleKey),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            )
            .decoration) {
          BoxDecoration(:final color?) ||
          ShapeDecoration(:final color?) => color,
          _ => fail('the bubble paints no background colour'),
        };
        final textColor =
            tester
                .widget<RichText>(
                  find.descendant(
                    of: find.byKey(textKey),
                    matching: find.byType(RichText),
                  ),
                )
                .text
                .style
                ?.color ??
            Colors.transparent;

        expect(
          textColor.contrastAgainst(background),
          greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
        );
      });
    }
  }
}
