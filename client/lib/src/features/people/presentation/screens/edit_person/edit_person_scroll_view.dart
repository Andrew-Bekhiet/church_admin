import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_photo_field.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_form_controller.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_metadata_catalog.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_error.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person/person_edit_church_and_spiritual_section.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person/person_edit_hobbies_tags_and_notes_section.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person/person_edit_household_section.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person/person_edit_identity_section.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person/person_edit_marital_status_and_type_section.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person/person_edit_memberships_section.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person/person_edit_pastoral_dates_section.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person/person_edit_work_section.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class EditPersonScrollView extends StatelessWidget {
  static const double floatingActionButtonClearance = 120;

  final PersonFormController form;
  final PersonMetadataCatalog metadata;
  final VoidCallback onImportFromContacts;
  final Future<Point?> Function(BuildContext) onChooseLocationOnMap;
  final VoidCallback? onDelete;

  const EditPersonScrollView({
    required this.form,
    required this.metadata,
    required this.onImportFromContacts,
    required this.onChooseLocationOnMap,
    required this.onDelete,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          stretch: true,
          pinned: true,
          expandedHeight: MediaQuery.sizeOf(context).width,
          actions: [
            if (onDelete case final onDelete?)
              IconButton(
                key: EditPersonScrollViewKeys.deleteButton,
                onPressed: onDelete,
                icon: const Icon(Symbols.delete),
                tooltip: Translations.of(context).people.edit.delete,
              ),
          ],
          flexibleSpace: ListenableBuilder(
            listenable: Listenable.merge([
              form.identity.name,
              form.color,
            ]),
            builder: (_, _) => AdvancedPhotoField<PersonEditError>(
              field: form.photo,
              object: form.personForPhotoPreview,
              canDelete: !form.isCreate,
              circleCrop: true,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.only(bottom: floatingActionButtonClearance),
          sliver: SliverToBoxAdapter(
            child: FocusScope(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PersonEditIdentitySection(
                      form: form.identity,
                      phones: form.phones,
                      onImportFromContacts: onImportFromContacts,
                    ),
                    PersonEditHouseholdSection(
                      form: form.household,
                      violations: form.shownViolations,
                      onChooseLocationOnMap: onChooseLocationOnMap,
                    ),
                    const Divider(),
                    PersonEditMembershipsSection(
                      form: form.memberships,
                      violations: form.shownViolations,
                    ),
                    PersonEditWorkSection(form: form.work, metadata: metadata),
                    const Divider(),
                    PersonEditMaritalStatusAndTypeSection(
                      form: form.maritalStatusAndType,
                      metadata: metadata,
                    ),
                    const Divider(),
                    PersonEditChurchAndSpiritualSection(
                      form: form.churchAndSpiritual,
                      metadata: metadata,
                      gender: form.maritalStatusAndType.gender,
                    ),
                    const Divider(),
                    PersonEditHobbiesTagsAndNotesSection(
                      form: form.hobbiesTagsAndNotes,
                      color: form.color,
                      metadata: metadata,
                    ),
                    PersonEditPastoralDatesSection(form: form.pastoralDates),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

abstract final class EditPersonScrollViewKeys extends WidgetKeys {
  static const Key deleteButton = ValueKey((
    EditPersonScrollViewKeys,
    #deleteButton,
  ));
}
