import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/data_checks/application/data_check_override_cubit.dart';
import 'package:church_admin/src/features/data_checks/application/data_check_override_state.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check_override.dart';
import 'package:church_admin/src/features/data_checks/presentation/data_check_override_error_message.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class DataCheckOverrideSelector extends StatelessWidget {
  static String get explanation => t.dataChecks.overrideSelector.explanation;

  const DataCheckOverrideSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);

    return BlocBuilder<DataCheckOverrideCubit, DataCheckOverrideState>(
      builder: (context, state) {
        final error = state.error;

        return Card.outlined(
          margin: EdgeInsets.zero,
          color: colorScheme.surfaceContainerHigh,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    const Icon(Symbols.tune, size: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            Translations.of(context)
                                .dataChecks
                                .overrideSelector
                                .title,
                            style: textTheme.titleSmall,
                          ),
                          Text(explanation, style: textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
                SegmentedButton<DataCheckOverride>(
                  key: DataCheckOverrideSelectorKeys.overrideButton,
                  expandedInsets: EdgeInsets.zero,
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                  ),
                  segments: [
                    for (final override in DataCheckOverride.values)
                      ButtonSegment(
                        value: override,
                        label: Text(
                          Translations.of(context).dataChecks
                              .overrideOption(context: override),
                          key: DataCheckOverrideSelectorKeys.segmentFor(
                            override,
                          ),
                        ),
                      ),
                  ],
                  selected: {state.dataCheck.userOverride},
                  onSelectionChanged: state.isSaving
                      ? null
                      : (selection) => context
                            .read<DataCheckOverrideCubit>()
                            .choose(selection.single),
                ),
                if (state.isSaving) const LinearProgressIndicator(),
                if (error != null)
                  Text(
                    error.message,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

abstract final class DataCheckOverrideSelectorKeys extends WidgetKeys {
  static const Key overrideButton = ValueKey((
    DataCheckOverrideSelectorKeys,
    #overrideButton,
  ));

  static Key segmentFor(DataCheckOverride override) =>
      ValueKey((DataCheckOverrideSelectorKeys, #segmentFor, override.name));
}
