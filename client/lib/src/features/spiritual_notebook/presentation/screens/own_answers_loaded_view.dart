import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answers_filter.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/own_answer_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/own_answers_empty_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/own_answers_header.dart';
import 'package:material_ui/material_ui.dart';

class OwnAnswersLoadedView extends StatelessWidget {
  final OwnAnswersLoaded state;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;
  final ValueChanged<OwnAnswersFilter> onFilter;
  final ValueChanged<String> onSearch;
  final ValueChanged<OwnAnswer> onOpenAnswer;

  const OwnAnswersLoadedView({
    required this.state,
    required this.onRefresh,
    required this.onRetry,
    required this.onFilter,
    required this.onSearch,
    required this.onOpenAnswer,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final months = state.shownByMonth;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsetsDirectional.all(16),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: OwnAnswersHeader(
                    state: state,
                    onRetry: onRetry,
                    onFilter: onFilter,
                    onSearch: onSearch,
                  ),
                ),
                if (state.emptyReasonFor(months) case final reason?)
                  SliverToBoxAdapter(
                    child: OwnAnswersEmptyView(
                      reason: reason,
                      isAllRead: state.isAllRead,
                    ),
                  ),
                for (final MapEntry(key: month, value: answers)
                    in months.entries) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: 20,
                        bottom: 8,
                      ),
                      child: Text(
                        month?.monthAndYear ??
                            Translations.of(context)
                                .notebookAnswers
                                .own
                                .withoutDate,
                        style: textTheme.titleMedium,
                      ),
                    ),
                  ),
                  SliverList.separated(
                    itemCount: answers.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final answer = answers[index];

                      return OwnAnswerCard(
                        answer: answer,
                        onTap: () => onOpenAnswer(answer),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
