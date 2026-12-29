import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/data_entry/application/object_edit/default_meeting_form_controller.dart';
import 'package:church_admin/src/features/data_entry/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/form_fields/advanced_checkbox_tile.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:material_ui/material_ui.dart';

class DefaultMeetingFields extends StatelessWidget {
  final DefaultMeetingFormController form;

  const DefaultMeetingFields({required this.form, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdvancedCheckboxTile<ObjectEditError>(
          key: DefaultMeetingFieldsKeys.isCreated,
          field: form.isCreated,
          title: 'إنشاء اجتماع افتراضي',
        ),
        ListenableBuilder(
          listenable: form.isCreated,
          builder: (_, _) => form.isCreated.fieldValue
              ? AdvancedTextInput<ObjectEditError>(
                  key: DefaultMeetingFieldsKeys.name,
                  field: form.name,
                  translateError: ObjectEditError.messageOf,
                  labelText: 'اسم الاجتماع',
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
