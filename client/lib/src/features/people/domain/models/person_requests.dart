import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/graphql/scalars/color.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/models/person_derived_data.dart';
import 'package:church_admin/src/features/people/domain/models/work_status.dart';
import 'package:uuid/uuid.dart';

extension PersonRequests on Person {
  Input_PersonsInsertInput toInsertInput() => Input_PersonsInsertInput(
    nationalId: nationalId,
    name: name,
    birthdate: birthdate,
    gender: gender.isMale,
    isShammas: isShammas,
    shammasLevelId: shammasLevel?.id.toUuid(),
    schoolId: school?.id.toUuid(),
    collegeId: college?.id.toUuid(),
    churchId: church?.id.toUuid(),
    fatherId: father?.id.toUuid(),
    workStatus: workStatus?.name,
    jobId: job?.id.toUuid(),
    jobDescription: jobDescription,
    qualificationId: qualification?.id.toUuid(),
    disciplineId: disciplineUnlessInKnownSchoolYear?.id.toUuid(),
    martialStatus: martialStatus?.name,
    personTypeId: personType?.id.toUuid(),
    stateId: state?.id.toUuid(),
    isServant: isServant,
    servingChurchId: servingChurch?.id.toUuid(),
    serviceType: serviceType,
    notes: notes,
    contacts: Input_ContactsArrRelInsertInput(
      data: contacts.map((c) => c.toInsertInput()).toList(),
    ),
    family: switch ((family, address)) {
      (null, final address?) => Input_FamiliesObjRelInsertInput(
        data: Family(
          id: Namespace.nil.value,
          name: name.split(' ').sublist(1).join(' '),
          address: address.copyWith(family: null),
          contacts: familyContacts,
        ).toInsertInput(),
      ),
      _ => null,
    },
    familyId: family?.id.toUuid(),
    storeId: store?.id.toUuid(),
    studyYearId: studyYear?.order,
    groups: switch (groups) {
      final groups? => Input_PersonsGroupsArrRelInsertInput(
        data: groups
            .map(
              (g) => Input_PersonsGroupsInsertInput(
                groupId: g.id.toUuid(),
              ),
            )
            .toList(),
      ),
      null => null,
    },
    services: switch (services) {
      final services? => Input_PersonsServicesArrRelInsertInput(
        data: services
            .map(
              (s) => Input_PersonsServicesInsertInput(
                serviceId: s.id.toUuid(),
              ),
            )
            .toList(),
      ),
      null => null,
    },
    uid: uid?.toUuid(),
    tags: switch (tags) {
      final tags? => Input_PersonsTagsArrRelInsertInput(
        data: tags
            .map(
              (t) => Input_PersonsTagsInsertInput(tagId: t.id.toUuid()),
            )
            .toList(),
      ),
      null => null,
    },
    hobbies: switch (hobbies) {
      final hobbies? => Input_PersonsHobbiesArrRelInsertInput(
        data: hobbies
            .map(
              (h) => Input_PersonsHobbiesInsertInput(
                hobbyId: h.id.toUuid(),
              ),
            )
            .toList(),
      ),
      null => null,
    },
    color: colorToInt(color),
    kodasHistory: Input_HistoryKodasHistoryArrRelInsertInput(
      data: [
        if (lastKodas case final lastKodas?)
          Input_HistoryKodasHistoryInsertInput(
            day: Input_HistoryAttendanceDaysObjRelInsertInput(
              data: Input_HistoryAttendanceDaysInsertInput(
                day: lastKodas.time,
              ),
              onConflict: Input_HistoryAttendanceDaysOnConflict(
                constraint:
                    Enum_HistoryAttendanceDaysConstraint.attendance_days_pkey,
                updateColumns: [
                  Enum_HistoryAttendanceDaysUpdateColumn.day,
                ],
              ),
            ),
          ),
      ],
      onConflict: Input_HistoryKodasHistoryOnConflict(
        constraint: Enum_HistoryKodasHistoryConstraint
            .kodas_history_day_id_person_id_key,
      ),
    ),
    confessionHistory: Input_HistoryConfessionHistoryArrRelInsertInput(
      data: [
        if (lastConfession case final lastConfession?)
          Input_HistoryConfessionHistoryInsertInput(
            day: Input_HistoryAttendanceDaysObjRelInsertInput(
              data: Input_HistoryAttendanceDaysInsertInput(
                day: lastConfession.time,
              ),
              onConflict: Input_HistoryAttendanceDaysOnConflict(
                constraint:
                    Enum_HistoryAttendanceDaysConstraint.attendance_days_pkey,
                updateColumns: [
                  Enum_HistoryAttendanceDaysUpdateColumn.day,
                ],
              ),
            ),
          ),
      ],
      onConflict: Input_HistoryConfessionHistoryOnConflict(
        constraint: Enum_HistoryConfessionHistoryConstraint
            .confession_history_day_id_person_id_key,
      ),
    ),
    visitHistory: Input_HistoryVisitHistoryArrRelInsertInput(
      data: [
        if (lastVisit case final lastVisit?)
          Input_HistoryVisitHistoryInsertInput(
            time: lastVisit.time,
            isFatherVisit: lastVisit.isFatherVisit,
            table: 'persons',
          ),
      ],
    ),
    callHistory: Input_HistoryCallHistoryArrRelInsertInput(
      data: [
        if (lastCall case final lastCall?)
          Input_HistoryCallHistoryInsertInput(
            time: lastCall.time,
          ),
      ],
    ),
  );

  Input_PersonsSetInput toUpdateInput(Person oldPerson) {
    Input_PersonsSetInput result = Input_PersonsSetInput();

    if (name != oldPerson.name) {
      result = result.copyWith(name: name);
    }

    if (nationalId != oldPerson.nationalId) {
      result = result.copyWith(nationalId: nationalId);
    }

    if (birthdate != oldPerson.birthdate) {
      result = result.copyWith(birthdate: birthdate);
    }

    if (jobDescription != oldPerson.jobDescription) {
      result = result.copyWith(jobDescription: jobDescription);
    }

    if (servingChurch?.id != oldPerson.servingChurch?.id) {
      result = result.copyWith(servingChurchId: servingChurch?.id.toUuid());
    }

    if (serviceType != oldPerson.serviceType) {
      result = result.copyWith(serviceType: serviceType);
    }

    if (isServant != oldPerson.isServant) {
      result = result.copyWith(
        isServant: isServant,
        servingChurchId: isServant ? result.servingChurchId : null,
        serviceType: isServant ? result.serviceType : null,
      );
    }

    if (notes != oldPerson.notes) {
      result = result.copyWith(notes: notes);
    }

    if (color != oldPerson.color) {
      result = result.copyWith(color: colorToInt(color));
    }

    if (shammasLevel?.id != oldPerson.shammasLevel?.id) {
      result = result.copyWith(shammasLevelId: shammasLevel?.id.toUuid());
    }

    if (school?.id != oldPerson.school?.id) {
      result = result.copyWith(schoolId: school?.id.toUuid());
    }

    if (college?.id != oldPerson.college?.id) {
      result = result.copyWith(collegeId: college?.id.toUuid());
    }

    if (studyYear?.order != oldPerson.studyYear?.order) {
      result = result.copyWith(
        studyYearId: studyYear?.order,
        schoolId: (studyYear?.order ?? 0) <= StudyYear.lastSchoolYearOrder
            ? school?.id.toUuid()
            : null,
        collegeId:
            (studyYear?.order ?? StudyYear.lastSchoolYearOrder) >=
                StudyYear.lastSchoolYearOrder
            ? college?.id.toUuid()
            : null,
      );
    }

    if (church?.id != oldPerson.church?.id) {
      result = result.copyWith(churchId: church?.id.toUuid());
    }

    if (father?.id != oldPerson.father?.id) {
      result = result.copyWith(fatherId: father?.id.toUuid());
    }

    if (job?.id != oldPerson.job?.id) {
      result = result.copyWith(jobId: job?.id.toUuid());
    }

    if (qualification?.id != oldPerson.qualification?.id) {
      result = result.copyWith(qualificationId: qualification?.id.toUuid());
    }

    if (disciplineUnlessInKnownSchoolYear?.id != oldPerson.discipline?.id) {
      result = result.copyWith(
        disciplineId: disciplineUnlessInKnownSchoolYear?.id.toUuid(),
      );
    }

    if (martialStatus != oldPerson.martialStatus) {
      result = result.copyWith(martialStatus: martialStatus?.name);
    }

    if (personType?.id != oldPerson.personType?.id) {
      result = result.copyWith(personTypeId: personType?.id.toUuid());
    }

    if (state?.id != oldPerson.state?.id) {
      result = result.copyWith(stateId: state?.id.toUuid());
    }

    if (family?.id != oldPerson.family?.id) {
      result = result.copyWith(familyId: family?.id.toUuid());
    }

    if (store?.id != oldPerson.store?.id) {
      result = result.copyWith(storeId: store?.id.toUuid());
    }

    if (workStatus != oldPerson.workStatus) {
      result = result.copyWith(
        workStatus: workStatus?.name,
        studyYearId: workStatus == WorkStatus.student
            ? result.studyYearId
            : null,
        schoolId:
            workStatus == WorkStatus.student &&
                (studyYear?.order ?? 0) <= StudyYear.lastSchoolYearOrder
            ? result.schoolId
            : null,
        collegeId:
            workStatus == WorkStatus.student &&
                (studyYear?.order ?? StudyYear.lastSchoolYearOrder) >=
                    StudyYear.lastSchoolYearOrder
            ? result.collegeId
            : null,
        jobId:
            workStatus == WorkStatus.employed ||
                workStatus == WorkStatus.retired
            ? result.jobId
            : null,
        jobDescription:
            workStatus == WorkStatus.employed ||
                workStatus == WorkStatus.retired
            ? result.jobDescription
            : null,
        qualificationId: workStatus != WorkStatus.student
            ? result.qualificationId
            : null,
      );
    }

    if (isShammas != oldPerson.isShammas) {
      result = result.copyWith(
        isShammas: isShammas,
        shammasLevelId: isShammas ? result.shammasLevelId : null,
      );
    }

    if (gender != oldPerson.gender) {
      final staysShammas = isShammas && gender.canBeShammas;

      result = result.copyWith(
        gender: gender.isMale,
        isShammas: staysShammas,
        shammasLevelId: staysShammas ? result.shammasLevelId : null,
      );
    }

    return result;
  }
}
