import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/advanced_search/application/searchable_types.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/list_arrangement.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/queryable_type.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/arrangement_second_line_section.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/arrangement_sort_section.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ListArrangementSheet extends ConsumerStatefulWidget {
  static Future<ListArrangement?> show(
    BuildContext context, {
    required QueryableType queryableType,
    required ListArrangement initialArrangement,
  }) => showModalBottomSheet<ListArrangement>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => ListArrangementSheet(
      queryableType: queryableType,
      initialArrangement: initialArrangement,
    ),
  );

  final QueryableType queryableType;
  final ListArrangement initialArrangement;

  const ListArrangementSheet({
    required this.queryableType,
    required this.initialArrangement,
    super.key,
  });

  @override
  ConsumerState<ListArrangementSheet> createState() =>
      _ListArrangementSheetState();
}

class _ListArrangementSheetState extends ConsumerState<ListArrangementSheet> {
  late final StreamSubscription<void> _configSubscription;
  late final _fields = ref.read(QueryableFields.provider);
  late final _searchableTypes = ref.read(SearchableTypes.provider);
  late ListArrangement _draft = _fields.allowedPartOfArrangement(
    widget.initialArrangement,
  );

  @override
  void initState() {
    super.initState();
    _configSubscription = ref
        .read(featureFlagsRepoProvider)
        .onConfigChanged
        .listen(
          (_) =>
              setState(() => _draft = _fields.allowedPartOfArrangement(_draft)),
        );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).advancedSearch;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 16,
              end: 16,
              bottom: 16,
            ),
            child: Text(
              texts.arrangementSheet.title(
                typeLabel: widget.queryableType.label,
              ),
              textAlign: TextAlign.center,
              style: TextTheme.of(context).titleLarge,
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  ArrangementSortSection(
                    queryableType: widget.queryableType,
                    fields: _fields,
                    searchableTypes: _searchableTypes,
                    arrangement: _draft,
                    onChanged: (arrangement) =>
                        setState(() => _draft = arrangement),
                  ),
                  ArrangementSecondLineSection(
                    queryableType: widget.queryableType,
                    fields: _fields,
                    searchableTypes: _searchableTypes,
                    entityIcon: widget.queryableType.withType(
                      ref.read(viewableObjectServiceProvider).getDefaultIconFor,
                    ),
                    arrangement: _draft,
                    onChanged: (arrangement) =>
                        setState(() => _draft = arrangement),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: ListArrangementSheetKeys.cancel,
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(texts.arrangementSheet.cancel),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      key: ListArrangementSheetKeys.save,
                      onPressed: () => Navigator.of(context).pop(_draft),
                      icon: const Icon(Symbols.check),
                      label: Text(texts.arrangementSheet.save),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_configSubscription.cancel());
    super.dispose();
  }
}

abstract final class ListArrangementSheetKeys extends WidgetKeys {
  static const save = ValueKey((ListArrangementSheetKeys, #save));
  static const cancel = ValueKey((ListArrangementSheetKeys, #cancel));
}
