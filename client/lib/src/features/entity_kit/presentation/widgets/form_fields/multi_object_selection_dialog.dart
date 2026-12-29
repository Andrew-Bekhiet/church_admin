import 'dart:async';

import 'package:church_admin/src/core/domain/entity/viewable.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/search_field.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/application/list_selection/list_selection_cubit.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_object_widget_config.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_list.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';

class MultiObjectSelectionDialog<T extends Viewable>
    extends ConsumerStatefulWidget {
  final String fieldLabel;
  final Set<T> selected;
  final ViewableObjectListController<T> Function(Stream<String?>)
  listController;
  final Future<T> Function(String)? onCreateCustom;

  const MultiObjectSelectionDialog({
    required this.fieldLabel,
    required this.selected,
    required this.listController,
    this.onCreateCustom,
    super.key,
  });

  @override
  ConsumerState<MultiObjectSelectionDialog<T>> createState() =>
      _MultiObjectSelectionDialogState<T>();
}

class _MultiObjectSelectionDialogState<T extends Viewable>
    extends ConsumerState<MultiObjectSelectionDialog<T>> {
  final BehaviorSubject<String?> _search = BehaviorSubject.seeded(null);
  late final ViewableObjectListController<T> _controller = widget
      .listController(_search);
  late final ListSelectionCubit _selection = ListSelectionCubit.alwaysActive(
    widget.selected,
  );

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).entityKit;
    final createCustom = widget.onCreateCustom;
    final canCreateFromSearch =
        createCustom != null &&
        ref.read(featureFlagsRepoProvider).canAddCustomObjects<T>();

    return AlertDialog(
      title: Text(texts.objectSelection.choose(label: widget.fieldLabel)),
      actions: [
        OutlinedButton(
          key: MultiObjectSelectionDialogKeys.doneButton,
          onPressed: () => Navigator.of(
            context,
          ).pop(_selection.state.selectedOfType<T>()),
          child: Text(texts.objectSelection.done),
        ),
      ],
      content: SizedBox(
        width: MediaQuery.sizeOf(context).width * 0.9,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SearchField(searchSink: _search),
            if (canCreateFromSearch)
              StreamBuilder(
                stream: Rx.combineLatest2(
                  _search.stream,
                  _controller.filteredObjectsStream,
                  (query, objects) => objects.isEmpty ? query : null,
                ),
                builder: (_, snapshot) => switch (snapshot.data) {
                  final newName? => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: OutlinedButton.icon(
                      key: MultiObjectSelectionDialogKeys.addCustomButton,
                      icon: const Icon(Symbols.add),
                      onPressed: () =>
                          unawaited(_createAndSelect(createCustom, newName)),
                      label: Text(texts.objectSelection.add(name: newName)),
                    ),
                  ),
                  null => const SizedBox.shrink(),
                },
              ),
            Expanded(
              child: ViewableObjectList<T>(
                objectsController: _controller,
                selection: _selection,
                viewableObjectWidgetConfig: ViewableObjectWidgetConfig(
                  forceShowSecondLine: false,
                  isDense: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createAndSelect(
    Future<T> Function(String) createCustom,
    String newName,
  ) async {
    final T created;
    try {
      created = await createCustom(newName);
    } on Exception catch (error, stackTrace) {
      if (!mounted) return;

      await LoggingService.I.showErrorDialogAndReport(
        context,
        LogRecord(
          error: error,
          stackTrace: stackTrace,
          data: {'objectType': '$T', 'newName': newName},
        ),
      );

      return;
    }
    if (!mounted) return;

    _selection.select(created);
    _search.add(null);
  }

  @override
  void dispose() {
    unawaited(_search.close());
    unawaited(_controller.dispose());
    unawaited(_selection.close());
    super.dispose();
  }
}

abstract final class MultiObjectSelectionDialogKeys extends WidgetKeys {
  static const Key addCustomButton = ValueKey((
    MultiObjectSelectionDialogKeys,
    #addCustomButton,
  ));
  static const Key doneButton = ValueKey((
    MultiObjectSelectionDialogKeys,
    #doneButton,
  ));
}
