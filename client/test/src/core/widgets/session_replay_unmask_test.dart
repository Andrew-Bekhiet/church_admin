import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() {
  const labelKey = ValueKey(#label);

  Future<void> pumpUnmaskedLabel(WidgetTester tester) => tester.pumpWidget(
    const Directionality(
      textDirection: TextDirection.rtl,
      child: SessionReplayUnmask(child: Text('الإعدادات', key: labelKey)),
    ),
  );

  Finder ancestorOfLabel(Type type) => find.ancestor(
    of: find.byKey(labelKey),
    matching: find.byType(type),
  );

  testWidgets('the label is revealed in PostHog replays', (tester) async {
    await pumpUnmaskedLabel(tester);

    expect(ancestorOfLabel(PostHogUnmaskWidget), findsOneWidget);
  });

  testWidgets('the label is revealed in Sentry replays', (tester) async {
    await pumpUnmaskedLabel(tester);

    expect(ancestorOfLabel(SentryUnmask), findsOneWidget);
  });
}
