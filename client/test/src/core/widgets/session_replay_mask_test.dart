import 'package:church_admin/src/core/widgets/session_replay_mask.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() {
  Future<void> pumpMaskedDrawing(WidgetTester tester) => tester.pumpWidget(
    const SessionReplayMask(child: SizedBox(key: _MaskedDrawingKeys.drawing)),
  );

  Finder ancestorOfDrawing(Type type) => find.ancestor(
    of: find.byKey(_MaskedDrawingKeys.drawing),
    matching: find.byType(type),
  );

  testWidgets('the drawing is hidden in PostHog replays', (tester) async {
    await pumpMaskedDrawing(tester);

    expect(ancestorOfDrawing(PostHogMaskWidget), findsOneWidget);
  });

  testWidgets('the drawing is hidden in Sentry replays', (tester) async {
    await pumpMaskedDrawing(tester);

    expect(ancestorOfDrawing(SentryMask), findsOneWidget);
  });
}

abstract final class _MaskedDrawingKeys extends WidgetKeys {
  static const Key drawing = ValueKey((_MaskedDrawingKeys, #drawing));
}
