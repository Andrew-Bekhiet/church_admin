import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/utils/change_report.dart';
import 'package:church_admin/src/core/utils/globals.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/utils/save_error_dialog.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/update_user_data/presentation/widgets/spirit_data_date_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class UpdateUserSpiritDataScreen extends ConsumerStatefulWidget {
  final Person userData;
  const UpdateUserSpiritDataScreen({required this.userData, super.key});

  @override
  ConsumerState<UpdateUserSpiritDataScreen> createState() =>
      _UpdateUserSpiritDataState();
}

class _UpdateUserSpiritDataState
    extends ConsumerState<UpdateUserSpiritDataScreen> {
  final _formKey = GlobalKey<FormState>();
  late DateTime? _lastCommunion = widget.userData.lastKodas?.time;
  late DateTime? _lastConfession = widget.userData.lastConfession?.time;
  late Person _lastSavedUserData = widget.userData;
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).updateUserData;

    return Scaffold(
      appBar: AppBar(
        title: Text(texts.spiritData.title),
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              Text(
                texts.spiritData.reminder,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 40),
              SpiritDataDateField(
                key: UpdateUserSpiritDataScreenKeys.lastCommunionField,
                label: texts.spiritData.lastCommunion,
                initialValue: _lastCommunion,
                onSaved: (v) => _lastCommunion = v,
              ),
              const SizedBox(height: 20),
              SpiritDataDateField(
                key: UpdateUserSpiritDataScreenKeys.lastConfessionField,
                label: texts.spiritData.lastConfession,
                initialValue: _lastConfession,
                onSaved: (v) => _lastConfession = v,
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        key: UpdateUserSpiritDataScreenKeys.saveButton,
        onPressed: _save,
        tooltip: texts.spiritData.save,
        child: const Icon(Symbols.done),
      ),
    );
  }

  Future<void> _save() async {
    final texts = Translations.of(context).updateUserData;

    if (_isSaving) return;

    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    form.save();

    final lastConfession = _lastConfession;
    final lastCommunion = _lastCommunion;
    if (lastConfession == null || lastCommunion == null) return;

    final recordedBy = ref.read(authBlocProvider).currentUser?.uid;
    final editedUserData = _lastSavedUserData.copyWith(
      lastConfession: LastRecordedByInfo(
        time: lastConfession,
        recordedBy: recordedBy,
      ),
      lastKodas: LastRecordedByInfo(
        time: lastCommunion,
        recordedBy: recordedBy,
      ),
    );

    try {
      _isSaving = true;

      scaffoldMessenger?.showSnackBar(
        SnackBar(
          content: Text(texts.spiritData.saving),
        ),
      );

      await ref
          .read(databaseServiceProvider)
          .persons
          .updatePersonSpiritData(
            personId: widget.userData.id,
            lastConfession: lastConfession,
            lastKodas: lastCommunion,
          );
      _lastSavedUserData = editedUserData;

      if (mounted) {
        scaffoldMessenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(texts.spiritData.saved),
            ),
          );
      }
    } on Exception catch (error, stackTrace) {
      scaffoldMessenger?.hideCurrentSnackBar();

      if (mounted) {
        await LoggingService.I.showSaveErrorDialogAndReport(
          context,
          LogRecord(
            moduleName: '$UpdateUserSpiritDataScreen',
            eventName: 'updateUserSpiritData',
            error: error,
            stackTrace: stackTrace,
            data: editedUserData.describeChangeForReport(
              from: _lastSavedUserData,
            ),
          ),
        );
      }
    } finally {
      _isSaving = false;
    }
  }
}

abstract final class UpdateUserSpiritDataScreenKeys extends WidgetKeys {
  static const Key lastCommunionField = ValueKey((
    UpdateUserSpiritDataScreenKeys,
    #lastCommunionField,
  ));
  static const Key lastConfessionField = ValueKey((
    UpdateUserSpiritDataScreenKeys,
    #lastConfessionField,
  ));
  static const Key saveButton = ValueKey((
    UpdateUserSpiritDataScreenKeys,
    #saveButton,
  ));
}
