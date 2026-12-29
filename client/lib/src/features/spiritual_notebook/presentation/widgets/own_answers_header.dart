import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class OwnAnswersHeader extends StatelessWidget {
  final OwnAnswersLoaded state;
  final VoidCallback onRetry;
  final ValueChanged<OwnAnswersFilter> onFilter;
  final ValueChanged<String> onSearch;

  const OwnAnswersHeader({
    required this.state,
    required this.onRetry,
    required this.onFilter,
    required this.onSearch,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isReading = state.readStatus is OwnAnswersReadRunning;
    final failure = switch (state.readStatus) {
      OwnAnswersReadFailed(:final error) => error.userMessage,
      _ => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (failure != null || !state.isAllRead)
          OwnAnswersReadNotice(
            key: OwnAnswersReadNoticeKeys.self,
            title: state.isAllRead
                ? 'ما قدرناش نحدّث إجاباتك'
                : 'لسه في إجابات ما وصلتش',
            message: failure,
            onRetry: isReading ? null : onRetry,
            isRetrying: isReading,
          ),
        if (!state.isNothingWritten) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final filter in OwnAnswersFilter.values)
                NotebookChoiceChip(
                  key: OwnAnswersHeaderKeys.filterFor(filter),
                  label: filter.label,
                  isSelected: state.filter == filter,
                  onSelected: (_) => onFilter(filter),
                ),
            ],
          ),
          TextField(
            key: OwnAnswersHeaderKeys.search,
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              hintText: 'دوّر في إجاباتك',
              prefixIcon: Icon(Symbols.search),
            ),
            onChanged: onSearch,
          ),
        ],
        if (state.isAllRead && state.versesCount > 0)
          Text(
            state.versesCount.versesCollectedInWords,
            key: OwnAnswersHeaderKeys.versesCount,
            style: TextTheme.of(context).bodySmall,
          ),
      ],
    );
  }
}

abstract final class OwnAnswersHeaderKeys extends WidgetKeys {
  static const Key search = ValueKey((OwnAnswersHeaderKeys, #search));
  static const Key versesCount = ValueKey((OwnAnswersHeaderKeys, #versesCount));

  static Key filterFor(OwnAnswersFilter filter) =>
      ValueKey((OwnAnswersHeaderKeys, #filterFor, filter));
}
