import 'package:flutter/widgets.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Hides what replays do not mask on their own, such as canvas drawings.
class SessionReplayMask extends StatelessWidget {
  final Widget child;

  const SessionReplayMask({required this.child, super.key});

  @override
  Widget build(BuildContext context) => PostHogMaskWidget(
    child: SentryMask(child),
  );
}
