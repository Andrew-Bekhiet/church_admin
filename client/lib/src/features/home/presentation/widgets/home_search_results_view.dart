import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_object_widget_config.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:church_admin/src/features/home/application/home_search_state.dart';
import 'package:church_admin/src/features/home/domain/models/home_search_section.dart';
import 'package:material_ui/material_ui.dart';

class HomeSearchResultsView extends StatelessWidget {
  final HomeSearchState state;

  const HomeSearchResultsView({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).home;
    final textTheme = TextTheme.of(context);

    return switch (state) {
      HomeSearchIdle() => Center(
        child: Text(
          texts.search.idle,
          key: HomeSearchResultsViewKeys.idleMessage,
          style: textTheme.headlineSmall,
        ),
      ),
      HomeSearchLoading() => const Center(child: CircularProgressIndicator()),
      HomeSearchNothingFound() => Center(
        child: Text(
          texts.search.nothingFound,
          key: HomeSearchResultsViewKeys.nothingFoundMessage,
          style: textTheme.headlineSmall,
        ),
      ),
      HomeSearchFailed() => Center(
        child: Text(
          texts.search.failed,
          key: HomeSearchResultsViewKeys.failedMessage,
          style: textTheme.headlineSmall,
        ),
      ),
      HomeSearchFound(:final sections) => ListView.builder(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        itemCount: sections.length,
        itemBuilder: (_, index) {
          final section = sections[index];

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
                child: Text(
                  section.label,
                  key: HomeSearchResultsViewKeys.sectionTitleFor(section),
                  style: textTheme.headlineSmall,
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (i, item) in section.items.indexed) ...[
                      if (i > 0) const Divider(),
                      ViewableObjectWidget(
                        item,
                        key: ValueKey(item.id),
                        config: const ViewableObjectWidgetConfig(
                          isDense: true,
                          forceShowSecondLine: false,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    };
  }
}

abstract final class HomeSearchResultsViewKeys extends WidgetKeys {
  static const Key idleMessage = ValueKey((
    HomeSearchResultsViewKeys,
    #idleMessage,
  ));
  static const Key nothingFoundMessage = ValueKey((
    HomeSearchResultsViewKeys,
    #nothingFoundMessage,
  ));
  static const Key failedMessage = ValueKey((
    HomeSearchResultsViewKeys,
    #failedMessage,
  ));

  static Key sectionTitleFor(HomeSearchSection section) => ValueKey((
    HomeSearchResultsViewKeys,
    #sectionTitleFor,
    section.label,
  ));
}
