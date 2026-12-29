import 'dart:async';

import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/fingerprint_ids_dao.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/fingerprint_attendance/application/fingerprint_employee_code_form_controller.dart';
import 'package:church_admin/src/features/fingerprint_attendance/application/fingerprint_ids_write.dart';
import 'package:church_admin/src/features/fingerprint_attendance/application/person_fingerprint_ids_cubit.dart';
import 'package:church_admin/src/features/fingerprint_attendance/application/person_fingerprint_ids_state.dart';
import 'package:church_admin/src/features/fingerprint_attendance/domain/models/fingerprint_employee_code_error.dart';
import 'package:church_admin/src/features/fingerprint_attendance/domain/models/person_fingerprint_id.dart';
import 'package:church_admin/src/features/fingerprint_attendance/presentation/widgets/person_fingerprint_id_tile.dart';
import 'package:church_admin/src/features/fingerprint_attendance/presentation/widgets/person_fingerprint_ids_sheet_notice.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class PersonFingerprintIdsSheet extends StatefulWidget {
  static Future<void> show(
    BuildContext context, {
    required FingerprintIdsDAO fingerprintIds,
    required Person person,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => BlocProvider(
        create: (_) => PersonFingerprintIdsCubit(
          personId: person.id,
          fingerprintIdsDao: fingerprintIds,
          loggingService: LoggingService.I,
        ),
        child: PersonFingerprintIdsSheet(personName: person.name),
      ),
    );
  }

  final String personName;

  const PersonFingerprintIdsSheet({required this.personName, super.key});

  @override
  State<PersonFingerprintIdsSheet> createState() =>
      _PersonFingerprintIdsSheetState();
}

class _PersonFingerprintIdsSheetState extends State<PersonFingerprintIdsSheet> {
  late final _form = FingerprintEmployeeCodeFormController(
    addEmployeeCode: (employeeCode) =>
        context.read<PersonFingerprintIdsCubit>().addEmployeeCode(employeeCode),
  );

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).fingerprintAttendance;
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);

    return BlocConsumer<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      listenWhen: (previous, current) => switch ((previous, current)) {
        (
          PersonFingerprintIdsLoaded(write: final previousWrite),
          PersonFingerprintIdsLoaded(write: final currentWrite),
        ) =>
          previousWrite != currentWrite,
        _ => false,
      },
      listener: (_, state) {
        if (state case PersonFingerprintIdsLoaded(:final write)) {
          _form.lockWhileWritingAndShowOutcomeOf(write);
        }
      },
      builder: (context, state) => SingleChildScrollView(
        reverse: true,
        padding: EdgeInsetsDirectional.only(
          start: 20,
          end: 20,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          spacing: 12,
          children: [
            Text(
              texts.idsSheet.title,
              style: textTheme.headlineSmall?.copyWith(fontWeight: .bold),
            ),
            Text(
              texts.idsSheet.subtitle(personName: widget.personName),
              style: textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            ...switch (state) {
              PersonFingerprintIdsLoading() => const [
                Padding(
                  key: PersonFingerprintIdsSheetKeys.loadingIndicator,
                  padding: EdgeInsetsDirectional.symmetric(vertical: 32),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
              PersonFingerprintIdsFailedToLoad() => [
                PersonFingerprintIdsSheetNotice(
                  key: PersonFingerprintIdsSheetKeys.loadErrorNotice,
                  icon: Symbols.cloud_off,
                  title: texts.idsSheet.loadErrorTitle,
                  detail: texts.idsSheet.loadErrorDetail,
                ),
              ],
              PersonFingerprintIdsLoaded(:final fingerprintIds, :final write) =>
                [
                  if (fingerprintIds.isEmpty)
                    PersonFingerprintIdsSheetNotice(
                      key: PersonFingerprintIdsSheetKeys.emptyNotice,
                      icon: Symbols.fingerprint,
                      title: texts.idsSheet.emptyTitle,
                      detail: texts.idsSheet.emptyDetail,
                    )
                  else
                    Column(
                      mainAxisSize: .min,
                      children: [
                        for (final fingerprintId in fingerprintIds)
                          PersonFingerprintIdTile(
                            fingerprintId: fingerprintId,
                            onRemove: state.acceptsWrites
                                ? () => _removeIfConfirmed(fingerprintId)
                                : null,
                          ),
                      ],
                    ),
                  AdvancedTextInput<FingerprintEmployeeCodeError>(
                    key: PersonFingerprintIdsSheetKeys.employeeCodeField,
                    field: _form.employeeCode,
                    translateError: FingerprintEmployeeCodeError.messageOf,
                    labelText: texts.idsSheet.newCodeLabel,
                    prefixIcon: const Icon(Symbols.dialpad),
                    keyboardType: TextInputType.text,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.done,
                    errorMaxLines: 3,
                    onSubmitted: (_) => _addEmployeeCodeIfValid(),
                  ),
                  AdvancedFieldBuilder<String, FingerprintEmployeeCodeError>(
                    field: _form.employeeCode,
                    builder: (_, _, _) => FilledButton.icon(
                      key: PersonFingerprintIdsSheetKeys.addButton,
                      onPressed: state.acceptsWrites && !_form.isBlank
                          ? _addEmployeeCodeIfValid
                          : null,
                      icon: switch (write) {
                        FingerprintIdsWriteInProgress() =>
                          CircularProgressIndicator(
                            strokeWidth: 2,
                            constraints: BoxConstraints.tight(
                              const Size.square(18),
                            ),
                          ),
                        _ => const Icon(Symbols.add),
                      },
                      label: Text(texts.idsSheet.addButton),
                    ),
                  ),
                ],
            },
          ],
        ),
      ),
    );
  }

  void _addEmployeeCodeIfValid() => unawaited(_form.submitIfValid());

  Future<void> _removeIfConfirmed(PersonFingerprintId fingerprintId) async {
    final texts = Translations.of(context).fingerprintAttendance;
    final cubit = context.read<PersonFingerprintIdsCubit>();
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmationDialog(
        title: texts.idsSheet.removeTitle(
          employeeCode: fingerprintId.employeeCode,
        ),
        explanation: texts.idsSheet.removeExplanation(
          personName: widget.personName,
        ),
        confirmLabel: texts.idsSheet.removeConfirm,
        isDestructive: true,
      ),
    );

    if (isConfirmed != true || !mounted) return;

    await cubit.remove(fingerprintId);
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }
}

abstract final class PersonFingerprintIdsSheetKeys extends WidgetKeys {
  static const Key loadingIndicator = ValueKey(
    (PersonFingerprintIdsSheetKeys, #loadingIndicator),
  );
  static const Key loadErrorNotice = ValueKey(
    (PersonFingerprintIdsSheetKeys, #loadErrorNotice),
  );
  static const Key emptyNotice = ValueKey(
    (PersonFingerprintIdsSheetKeys, #emptyNotice),
  );
  static const Key employeeCodeField = ValueKey(
    (PersonFingerprintIdsSheetKeys, #employeeCodeField),
  );
  static const Key addButton = ValueKey(
    (PersonFingerprintIdsSheetKeys, #addButton),
  );
}
