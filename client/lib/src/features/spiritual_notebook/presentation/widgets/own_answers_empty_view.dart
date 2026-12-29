import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answers_empty_reason.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class OwnAnswersEmptyView extends StatelessWidget {
  final OwnAnswersEmptyReason reason;
  final bool isAllRead;

  const OwnAnswersEmptyView({
    required this.reason,
    required this.isAllRead,
    super.key,
  });

  @override
  Widget build(BuildContext context) => switch (reason) {
    OwnAnswersEmptyReason.nothingWritten => const CoreStatusView(
      key: OwnAnswersEmptyViewKeys.nothingWritten,
      icon: Symbols.edit_note,
      title: 'لسه مكتبتش إجابات',
      subtitle: 'أول ما تجاوب سؤال هتلاقيه هنا.',
    ),
    OwnAnswersEmptyReason.nothingUnderChip => CoreStatusView(
      key: OwnAnswersEmptyViewKeys.nothingUnderChip,
      icon: Symbols.edit_note,
      title: 'لسه مفيش حاجة هنا',
      subtitle: isAllRead
          ? 'مفيش إجابات تحت الاختيار ده لسه.'
          : 'دوّرنا في اللي وصل بس.',
    ),
    OwnAnswersEmptyReason.nothingFound => CoreStatusView(
      key: OwnAnswersEmptyViewKeys.nothingFound,
      icon: Symbols.search_off,
      title: 'مفيش إجابة بالشكل ده',
      subtitle: isAllRead
          ? 'جرّب كلمة تانية أو اختار «الكل».'
          : 'دوّرنا في اللي وصل بس.',
    ),
  };
}

abstract final class OwnAnswersEmptyViewKeys extends WidgetKeys {
  static const Key nothingWritten = ValueKey(
    (OwnAnswersEmptyViewKeys, #nothingWritten),
  );
  static const Key nothingUnderChip = ValueKey(
    (OwnAnswersEmptyViewKeys, #nothingUnderChip),
  );
  static const Key nothingFound = ValueKey(
    (OwnAnswersEmptyViewKeys, #nothingFound),
  );
}
