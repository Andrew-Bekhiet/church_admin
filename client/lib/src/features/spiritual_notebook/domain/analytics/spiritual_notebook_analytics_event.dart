part of 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';

sealed class SpiritualNotebookAnalyticsEvent extends AnalyticsEvent {
  @override
  String get category => 'spiritual_notebook';

  const SpiritualNotebookAnalyticsEvent();
}

final class RuleChangesPromptAnswer extends SpiritualNotebookAnalyticsEvent {
  final bool isDiscarded;

  @override
  String get objectAction => 'rule_changes_prompt_answer';

  @override
  Json get properties => {'is_discarded': isDiscarded};

  const RuleChangesPromptAnswer({required this.isDiscarded});
}
