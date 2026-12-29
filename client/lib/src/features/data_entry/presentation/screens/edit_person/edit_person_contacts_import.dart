import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/contacts/application/phone_contacts_edit/phone_contacts_form_controller.dart';
import 'package:church_admin/src/features/data_entry/application/contacts_service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/device_contacts_import_outcome.dart';
import 'package:church_admin/src/features/data_entry/domain/person_edit/person_edit_error.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/contact_import_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

class EditPersonContactsImport {
  final PhoneContactsFormController _phoneContacts;
  final AdvancedTextFieldController<PersonEditError> _name;

  const EditPersonContactsImport({
    required this._phoneContacts,
    required this._name,
  });

  Future<void> run(BuildContext context) async {
    FocusScope.of(context).requestFocus();
    final permissionStatus = await Permission.contacts.request();
    if (permissionStatus != PermissionStatus.granted &&
        permissionStatus != PermissionStatus.limited) {
      AnalyticsService.I.track(
        const DeviceContactsImportAttempt(
          DeviceContactsImportOutcome.permissionDenied,
        ),
      );

      return;
    }
    final contact = await ContactsService.I.pickContact();
    if (contact == null) {
      AnalyticsService.I.track(
        const DeviceContactsImportAttempt(
          DeviceContactsImportOutcome.pickCancelled,
        ),
      );

      return;
    }
    if (!context.mounted) return;

    final result =
        await showDialog<
          ({bool useContactName, Set<({String label, String number})> numbers})
        >(
          context: context,
          builder: (_) => ContactImportDialog(contact: contact),
        );
    if (result == null) {
      AnalyticsService.I.track(
        const DeviceContactsImportAttempt(
          DeviceContactsImportOutcome.dialogCancelled,
        ),
      );

      return;
    }
    if (!context.mounted) return;

    AnalyticsService.I.track(
      DeviceContactsImportAttempt(
        DeviceContactsImportOutcome.imported,
        importedNumberCount: result.numbers.length,
        isNameUsed: result.useContactName,
      ),
    );
    _phoneContacts.importNumbers(result.numbers);
    if (result.useContactName) _name.setValue(contact.displayName ?? '');
  }
}
