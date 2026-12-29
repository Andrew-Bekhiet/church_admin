import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_checkbox_tile.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/meetings/application/object_edit/default_meeting_form_controller.dart';
import 'package:material_ui/material_ui.dart';

class DefaultMeetingFields extends StatelessWidget {
  final DefaultMeetingFormController form;

  const DefaultMeetingFields({required this.form, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).meetings;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdvancedCheckboxTile<ObjectEditError>(
          key: DefaultMeetingFieldsKeys.isCreated,
          field: form.isCreated,
          title: texts.defaultMeeting.createTitle,
        ),
        ListenableBuilder(
          listenable: form.isCreated,
          builder: (context, _) => form.isCreated.fieldValue
              ? AdvancedTextInput<ObjectEditError>(
                  key: DefaultMeetingFieldsKeys.name,
                  field: form.name,
                  translateError: (error) =>
                      Translations.of(context).entityKit
                          .editError(error: error),
                  labelText: texts.defaultMeeting.nameLabel,
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

abstract final class DefaultMeetingFieldsKeys extends WidgetKeys {
  static const Key isCreated = ValueKey((DefaultMeetingFieldsKeys, #isCreated));
  static const Key name = ValueKey((DefaultMeetingFieldsKeys, #name));
}
