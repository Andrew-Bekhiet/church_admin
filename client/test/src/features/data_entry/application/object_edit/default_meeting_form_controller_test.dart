import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/features/data_entry/application/object_edit/default_meeting_form_controller.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_edit_error.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AdvancedTextFieldController<ObjectEditError> ownerName;
  late DefaultMeetingFormController form;

  setUp(() {
    ownerName = AdvancedTextFieldController<ObjectEditError>();
    form = DefaultMeetingFormController(ownerName: ownerName);
  });

  tearDown(() {
    form.dispose();
    ownerName.dispose();
  });

  group('the suggested meeting name', () {
    test('drops the service prefix of the owner', () {
      ownerName.setValue('خدمة ابتدائي');

      expect(form.name.fieldValue, 'اجتماع ابتدائي');
    });

    test('prefixes any other owner name', () {
      ownerName.setValue('أسرة الشباب');

      expect(form.name.fieldValue, 'اجتماع أسرة الشباب');
    });

    test('stops following the owner once the user renames the meeting', () {
      ownerName.setValue('خدمة ابتدائي');
      form.name.setValue('اجتماع الجمعة');

      ownerName.setValue('خدمة إعدادي');

      expect(form.name.fieldValue, 'اجتماع الجمعة');
    });
  });

  test('a default meeting cannot be created without a name', () async {
    form.name.setValue('');

    expect(await form.validate(), isFalse);
    expect(form.name.error, ObjectEditError.defaultMeetingNameRequired);
  });
}
