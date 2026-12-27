import 'package:church_admin/src/core/domain/entity/viewable.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/search_field.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/application/list_selection/list_selection_cubit.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_object_widget_config.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/tappable_form_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_list.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';

class MultiObjectSelectionField<T extends Viewable> extends ConsumerWidget {
  final ViewableObjectListController<T> Function(Stream<String?>)
  listController;
  final Widget? Function(BuildContext, FormFieldState<Set<T>>) builder;
  final Set<T> initialValue;
  final String labelText;
  final bool nullable;

  final ItemBuilder<T>? itemBuilder;
  final AutovalidateMode? autovalidateMode;
  final FocusNode? focusNode;
  final InputDecoration? decoration;

  final Future<T> Function(String)? onCreateCustom;

  final String? Function(Set<T>?)? validator;
  final void Function(Set<T>?)? onSaved;
  final void Function(Set<T>?)? onChanged;

  const MultiObjectSelectionField({
    required this.listController,
    required this.builder,
    required this.initialValue,
    required this.labelText,
    this.nullable = true,
    this.itemBuilder,
    this.onCreateCustom,
    this.validator,
    this.autovalidateMode,
    this.onSaved,
    this.onChanged,
    this.focusNode,
    this.decoration,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).entityKit;
    final featureFlagsRepo = ref.read(featureFlagsRepoProvider);

    return TappableFormField<Set<T>>(
      initialValue: initialValue,
      autovalidateMode: autovalidateMode,
      focusNode: focusNode,
      onSaved: onSaved,
      validator: validator,
      onTap: (state) async {
        final focusScope = FocusScope.of(context);
        final search = BehaviorSubject<String?>.seeded(null);
        final controller = listController(search);
        final selection = ListSelectionCubit.alwaysActive(
          state.value ?? const {},
        );
        final rslt = await showDialog<Set<T>?>(
          context: state.context,
          builder: (context) {
            return AlertDialog(
              title: Text(texts.objectSelection.choose(label: labelText)),
              actions: [
                OutlinedButton(
                  key: MultiObjectSelectionFieldKeys.doneButton,
                  onPressed: () => Navigator.of(
                    context,
                  ).pop(selection.state.selectedOfType<T>()),
                  child: Text(texts.objectSelection.done),
                ),
              ],
              content: SizedBox(
                width: MediaQuery.sizeOf(context).width * 0.9,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SearchField(
                      searchSink: search,
                    ),
                    if (onCreateCustom != null &&
                        featureFlagsRepo.canAddCustomObjects<T>())
                      StreamBuilder(
                        stream: Rx.combineLatest2(
                          search.stream,
                          controller.filteredObjectsStream,
                          (query, objects) => objects.isEmpty ? query : null,
                        ),
                        builder: (_, snapshot) {
                          if (snapshot.data case final newName?) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: OutlinedButton.icon(
                                key: MultiObjectSelectionFieldKeys
                                    .addCustomButton,
                                icon: const Icon(Symbols.add),
                                onPressed: () async {
                                  final customObject = await onCreateCustom
                                      ?.call(newName);
                                  if (search.isClosed) return;
                                  if (customObject != null) {
                                    selection.select(customObject);
                                  }
                                  search.add(null);
                                },
                                label: Text(
                                  texts.objectSelection.add(name: newName),
                                ),
                              ),
                            );
                          }

                          return const SizedBox.shrink();
                        },
                      ),
                    Expanded(
                      child: ViewableObjectList<T>(
                        objectsController: controller,
                        selection: selection,
                        viewableObjectWidgetConfig: ViewableObjectWidgetConfig(
                          forceShowSecondLine: false,
                          isDense: true,
                        ),
                        itemBuilder: itemBuilder,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
        await search.close();
        await selection.close();
        await controller.dispose();

        if (rslt != null && rslt != state.value) {
          state.didChange(rslt);
          onChanged?.call(rslt);
          if (nullable) focusScope.nextFocus();
        }
      },
      decoration: (_, state) {
        final inputDecoration = InputDecoration(
          labelText: labelText,
          errorText: state.errorText,
          suffixIcon: nullable && state.value != null
              ? IconButton(
                  tooltip: texts.objectSelection.clearTooltip,
                  onPressed: () {
                    state.didChange(null);
                    onChanged?.call(null);
                  },
                  icon: const Icon(Symbols.delete),
                )
              : null,
        );

        return decoration?.copyWith(
              labelText: decoration?.labelText ?? labelText,
              errorText: inputDecoration.errorText,
              suffixIcon: inputDecoration.suffixIcon,
            ) ??
            inputDecoration;
      },
      builder: builder,
    );
  }
}

abstract final class MultiObjectSelectionFieldKeys extends WidgetKeys {
  static const Key doneButton = ValueKey((
    MultiObjectSelectionFieldKeys,
    #doneButton,
  ));
  static const Key addCustomButton = ValueKey((
    MultiObjectSelectionFieldKeys,
    #addCustomButton,
  ));
}
