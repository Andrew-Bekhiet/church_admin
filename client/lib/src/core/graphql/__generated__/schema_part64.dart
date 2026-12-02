// Part 64 of the schema
part of "schema.graphql.dart";

abstract class CopyWith_Input_MeetingFilterInput<TRes> {
  factory CopyWith_Input_MeetingFilterInput(
    Input_MeetingFilterInput instance,
    TRes Function(Input_MeetingFilterInput) then,
  ) = _CopyWithImpl_Input_MeetingFilterInput;

  factory CopyWith_Input_MeetingFilterInput.stub(TRes res) =
      _CopyWithStubImpl_Input_MeetingFilterInput;

  TRes call({
    List<Input_MeetingFilterInput>? and,
    List<Input_MeetingFilterInput>? or,
    List<Input_MeetingFilterInput>? not,
    Input_MeetingFilterId? id,
    Input_MeetingFilterName? name,
    Input_MeetingFilterServiceId? serviceId,
    Input_MeetingFilterServiceStudyYear? serviceStudyYear,
    Input_MeetingFilterServiceGender? serviceGender,
    Input_MeetingFilterGroupId? groupId,
    Input_MeetingFilterAudience? audience,
    Input_MeetingFilterIsArchived? isArchived,
    Input_MeetingFilterColor? color,
    Input_MeetingFilterShowKodasCheckbox? showKodasCheckbox,
    Input_MeetingFilterAutoAttendanceWeekday? autoAttendanceWeekday,
    Input_MeetingFilterAutoAttendanceStartTime? autoAttendanceStartTime,
    Input_MeetingFilterAutoAttendanceEndTime? autoAttendanceEndTime,
    Input_MeetingFilterAutoCommunionStartTime? autoCommunionStartTime,
    Input_MeetingFilterAutoCommunionEndTime? autoCommunionEndTime,
    Input_MeetingFilterAutoAttendanceRecordsServants?
    autoAttendanceRecordsServants,
    Input_GroupFilterInput? group,
    Input_ServiceFilterInput? service,
    Input_StudyYearFilterInput? studyYear,
    Input_AttendanceRecordFilterInput? attendanceRecords,
    Input_MeetingDayFilterInput? days,
    Input_RosterEntryFilterInput? rosterEntries,
    Input_MeetingFilterServiceName? serviceName,
    Input_MeetingFilterGroupName? groupName,
    Input_MeetingFilterStudyYearOrder? studyYearOrder,
  });
  TRes and(
    Iterable<Input_MeetingFilterInput>? Function(
      Iterable<CopyWith_Input_MeetingFilterInput<Input_MeetingFilterInput>>?,
    )
    _fn,
  );
  TRes or(
    Iterable<Input_MeetingFilterInput>? Function(
      Iterable<CopyWith_Input_MeetingFilterInput<Input_MeetingFilterInput>>?,
    )
    _fn,
  );
  TRes not(
    Iterable<Input_MeetingFilterInput>? Function(
      Iterable<CopyWith_Input_MeetingFilterInput<Input_MeetingFilterInput>>?,
    )
    _fn,
  );
  CopyWith_Input_MeetingFilterId<TRes> get id;
  CopyWith_Input_MeetingFilterName<TRes> get name;
  CopyWith_Input_MeetingFilterServiceId<TRes> get serviceId;
  CopyWith_Input_MeetingFilterServiceStudyYear<TRes> get serviceStudyYear;
  CopyWith_Input_MeetingFilterServiceGender<TRes> get serviceGender;
  CopyWith_Input_MeetingFilterGroupId<TRes> get groupId;
  CopyWith_Input_MeetingFilterAudience<TRes> get audience;
  CopyWith_Input_MeetingFilterIsArchived<TRes> get isArchived;
  CopyWith_Input_MeetingFilterColor<TRes> get color;
  CopyWith_Input_MeetingFilterShowKodasCheckbox<TRes> get showKodasCheckbox;
  CopyWith_Input_MeetingFilterAutoAttendanceWeekday<TRes>
  get autoAttendanceWeekday;
  CopyWith_Input_MeetingFilterAutoAttendanceStartTime<TRes>
  get autoAttendanceStartTime;
  CopyWith_Input_MeetingFilterAutoAttendanceEndTime<TRes>
  get autoAttendanceEndTime;
  CopyWith_Input_MeetingFilterAutoCommunionStartTime<TRes>
  get autoCommunionStartTime;
  CopyWith_Input_MeetingFilterAutoCommunionEndTime<TRes>
  get autoCommunionEndTime;
  CopyWith_Input_MeetingFilterAutoAttendanceRecordsServants<TRes>
  get autoAttendanceRecordsServants;
  CopyWith_Input_GroupFilterInput<TRes> get group;
  CopyWith_Input_ServiceFilterInput<TRes> get service;
  CopyWith_Input_StudyYearFilterInput<TRes> get studyYear;
  CopyWith_Input_AttendanceRecordFilterInput<TRes> get attendanceRecords;
  CopyWith_Input_MeetingDayFilterInput<TRes> get days;
  CopyWith_Input_RosterEntryFilterInput<TRes> get rosterEntries;
  CopyWith_Input_MeetingFilterServiceName<TRes> get serviceName;
  CopyWith_Input_MeetingFilterGroupName<TRes> get groupName;
  CopyWith_Input_MeetingFilterStudyYearOrder<TRes> get studyYearOrder;
}

class _CopyWithImpl_Input_MeetingFilterInput<TRes>
    implements CopyWith_Input_MeetingFilterInput<TRes> {
  _CopyWithImpl_Input_MeetingFilterInput(this._instance, this._then);

  final Input_MeetingFilterInput _instance;

  final TRes Function(Input_MeetingFilterInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? and = _undefined,
    Object? or = _undefined,
    Object? not = _undefined,
    Object? id = _undefined,
    Object? name = _undefined,
    Object? serviceId = _undefined,
    Object? serviceStudyYear = _undefined,
    Object? serviceGender = _undefined,
    Object? groupId = _undefined,
    Object? audience = _undefined,
    Object? isArchived = _undefined,
    Object? color = _undefined,
    Object? showKodasCheckbox = _undefined,
    Object? autoAttendanceWeekday = _undefined,
    Object? autoAttendanceStartTime = _undefined,
    Object? autoAttendanceEndTime = _undefined,
    Object? autoCommunionStartTime = _undefined,
    Object? autoCommunionEndTime = _undefined,
    Object? autoAttendanceRecordsServants = _undefined,
    Object? group = _undefined,
    Object? service = _undefined,
    Object? studyYear = _undefined,
    Object? attendanceRecords = _undefined,
    Object? days = _undefined,
    Object? rosterEntries = _undefined,
    Object? serviceName = _undefined,
    Object? groupName = _undefined,
    Object? studyYearOrder = _undefined,
  }) => _then(
    Input_MeetingFilterInput._({
      ..._instance._$data,
      if (and != _undefined) 'and': (and as List<Input_MeetingFilterInput>?),
      if (or != _undefined) 'or': (or as List<Input_MeetingFilterInput>?),
      if (not != _undefined) 'not': (not as List<Input_MeetingFilterInput>?),
      if (id != _undefined) 'id': (id as Input_MeetingFilterId?),
      if (name != _undefined) 'name': (name as Input_MeetingFilterName?),
      if (serviceId != _undefined)
        'serviceId': (serviceId as Input_MeetingFilterServiceId?),
      if (serviceStudyYear != _undefined)
        'serviceStudyYear':
            (serviceStudyYear as Input_MeetingFilterServiceStudyYear?),
      if (serviceGender != _undefined)
        'serviceGender': (serviceGender as Input_MeetingFilterServiceGender?),
      if (groupId != _undefined)
        'groupId': (groupId as Input_MeetingFilterGroupId?),
      if (audience != _undefined)
        'audience': (audience as Input_MeetingFilterAudience?),
      if (isArchived != _undefined)
        'isArchived': (isArchived as Input_MeetingFilterIsArchived?),
      if (color != _undefined) 'color': (color as Input_MeetingFilterColor?),
      if (showKodasCheckbox != _undefined)
        'showKodasCheckbox':
            (showKodasCheckbox as Input_MeetingFilterShowKodasCheckbox?),
      if (autoAttendanceWeekday != _undefined)
        'autoAttendanceWeekday':
            (autoAttendanceWeekday
                as Input_MeetingFilterAutoAttendanceWeekday?),
      if (autoAttendanceStartTime != _undefined)
        'autoAttendanceStartTime':
            (autoAttendanceStartTime
                as Input_MeetingFilterAutoAttendanceStartTime?),
      if (autoAttendanceEndTime != _undefined)
        'autoAttendanceEndTime':
            (autoAttendanceEndTime
                as Input_MeetingFilterAutoAttendanceEndTime?),
      if (autoCommunionStartTime != _undefined)
        'autoCommunionStartTime':
            (autoCommunionStartTime
                as Input_MeetingFilterAutoCommunionStartTime?),
      if (autoCommunionEndTime != _undefined)
        'autoCommunionEndTime':
            (autoCommunionEndTime as Input_MeetingFilterAutoCommunionEndTime?),
      if (autoAttendanceRecordsServants != _undefined)
        'autoAttendanceRecordsServants':
            (autoAttendanceRecordsServants
                as Input_MeetingFilterAutoAttendanceRecordsServants?),
      if (group != _undefined) 'group': (group as Input_GroupFilterInput?),
      if (service != _undefined)
        'service': (service as Input_ServiceFilterInput?),
      if (studyYear != _undefined)
        'studyYear': (studyYear as Input_StudyYearFilterInput?),
      if (attendanceRecords != _undefined)
        'attendanceRecords':
            (attendanceRecords as Input_AttendanceRecordFilterInput?),
      if (days != _undefined) 'days': (days as Input_MeetingDayFilterInput?),
      if (rosterEntries != _undefined)
        'rosterEntries': (rosterEntries as Input_RosterEntryFilterInput?),
      if (serviceName != _undefined)
        'serviceName': (serviceName as Input_MeetingFilterServiceName?),
      if (groupName != _undefined)
        'groupName': (groupName as Input_MeetingFilterGroupName?),
      if (studyYearOrder != _undefined)
        'studyYearOrder':
            (studyYearOrder as Input_MeetingFilterStudyYearOrder?),
    }),
  );

  TRes and(
    Iterable<Input_MeetingFilterInput>? Function(
      Iterable<CopyWith_Input_MeetingFilterInput<Input_MeetingFilterInput>>?,
    )
    _fn,
  ) => call(
    and: _fn(
      _instance.and?.map((e) => CopyWith_Input_MeetingFilterInput(e, (i) => i)),
    )?.toList(),
  );

  TRes or(
    Iterable<Input_MeetingFilterInput>? Function(
      Iterable<CopyWith_Input_MeetingFilterInput<Input_MeetingFilterInput>>?,
    )
    _fn,
  ) => call(
    or: _fn(
      _instance.or?.map((e) => CopyWith_Input_MeetingFilterInput(e, (i) => i)),
    )?.toList(),
  );

  TRes not(
    Iterable<Input_MeetingFilterInput>? Function(
      Iterable<CopyWith_Input_MeetingFilterInput<Input_MeetingFilterInput>>?,
    )
    _fn,
  ) => call(
    not: _fn(
      _instance.not?.map((e) => CopyWith_Input_MeetingFilterInput(e, (i) => i)),
    )?.toList(),
  );

  CopyWith_Input_MeetingFilterId<TRes> get id {
    final local$id = _instance.id;
    return local$id == null
        ? CopyWith_Input_MeetingFilterId.stub(_then(_instance))
        : CopyWith_Input_MeetingFilterId(local$id, (e) => call(id: e));
  }

  CopyWith_Input_MeetingFilterName<TRes> get name {
    final local$name = _instance.name;
    return local$name == null
        ? CopyWith_Input_MeetingFilterName.stub(_then(_instance))
        : CopyWith_Input_MeetingFilterName(local$name, (e) => call(name: e));
  }

  CopyWith_Input_MeetingFilterServiceId<TRes> get serviceId {
    final local$serviceId = _instance.serviceId;
    return local$serviceId == null
        ? CopyWith_Input_MeetingFilterServiceId.stub(_then(_instance))
        : CopyWith_Input_MeetingFilterServiceId(
            local$serviceId,
            (e) => call(serviceId: e),
          );
  }

  CopyWith_Input_MeetingFilterServiceStudyYear<TRes> get serviceStudyYear {
    final local$serviceStudyYear = _instance.serviceStudyYear;
    return local$serviceStudyYear == null
        ? CopyWith_Input_MeetingFilterServiceStudyYear.stub(_then(_instance))
        : CopyWith_Input_MeetingFilterServiceStudyYear(
            local$serviceStudyYear,
            (e) => call(serviceStudyYear: e),
          );
  }

  CopyWith_Input_MeetingFilterServiceGender<TRes> get serviceGender {
    final local$serviceGender = _instance.serviceGender;
    return local$serviceGender == null
        ? CopyWith_Input_MeetingFilterServiceGender.stub(_then(_instance))
        : CopyWith_Input_MeetingFilterServiceGender(
            local$serviceGender,
            (e) => call(serviceGender: e),
          );
  }

  CopyWith_Input_MeetingFilterGroupId<TRes> get groupId {
    final local$groupId = _instance.groupId;
    return local$groupId == null
        ? CopyWith_Input_MeetingFilterGroupId.stub(_then(_instance))
        : CopyWith_Input_MeetingFilterGroupId(
            local$groupId,
            (e) => call(groupId: e),
          );
  }

  CopyWith_Input_MeetingFilterAudience<TRes> get audience {
    final local$audience = _instance.audience;
    return local$audience == null
        ? CopyWith_Input_MeetingFilterAudience.stub(_then(_instance))
        : CopyWith_Input_MeetingFilterAudience(
            local$audience,
            (e) => call(audience: e),
          );
  }

  CopyWith_Input_MeetingFilterIsArchived<TRes> get isArchived {
    final local$isArchived = _instance.isArchived;
    return local$isArchived == null
        ? CopyWith_Input_MeetingFilterIsArchived.stub(_then(_instance))
        : CopyWith_Input_MeetingFilterIsArchived(
            local$isArchived,
            (e) => call(isArchived: e),
          );
  }

  CopyWith_Input_MeetingFilterColor<TRes> get color {
    final local$color = _instance.color;
    return local$color == null
        ? CopyWith_Input_MeetingFilterColor.stub(_then(_instance))
        : CopyWith_Input_MeetingFilterColor(local$color, (e) => call(color: e));
  }

  CopyWith_Input_MeetingFilterShowKodasCheckbox<TRes> get showKodasCheckbox {
    final local$showKodasCheckbox = _instance.showKodasCheckbox;
    return local$showKodasCheckbox == null
        ? CopyWith_Input_MeetingFilterShowKodasCheckbox.stub(_then(_instance))
        : CopyWith_Input_MeetingFilterShowKodasCheckbox(
            local$showKodasCheckbox,
            (e) => call(showKodasCheckbox: e),
          );
  }

  CopyWith_Input_MeetingFilterAutoAttendanceWeekday<TRes>
  get autoAttendanceWeekday {
    final local$autoAttendanceWeekday = _instance.autoAttendanceWeekday;
    return local$autoAttendanceWeekday == null
        ? CopyWith_Input_MeetingFilterAutoAttendanceWeekday.stub(
            _then(_instance),
          )
        : CopyWith_Input_MeetingFilterAutoAttendanceWeekday(
            local$autoAttendanceWeekday,
            (e) => call(autoAttendanceWeekday: e),
          );
  }

  CopyWith_Input_MeetingFilterAutoAttendanceStartTime<TRes>
  get autoAttendanceStartTime {
    final local$autoAttendanceStartTime = _instance.autoAttendanceStartTime;
    return local$autoAttendanceStartTime == null
        ? CopyWith_Input_MeetingFilterAutoAttendanceStartTime.stub(
            _then(_instance),
          )
        : CopyWith_Input_MeetingFilterAutoAttendanceStartTime(
            local$autoAttendanceStartTime,
            (e) => call(autoAttendanceStartTime: e),
          );
  }

  CopyWith_Input_MeetingFilterAutoAttendanceEndTime<TRes>
  get autoAttendanceEndTime {
    final local$autoAttendanceEndTime = _instance.autoAttendanceEndTime;
    return local$autoAttendanceEndTime == null
        ? CopyWith_Input_MeetingFilterAutoAttendanceEndTime.stub(
            _then(_instance),
          )
        : CopyWith_Input_MeetingFilterAutoAttendanceEndTime(
            local$autoAttendanceEndTime,
            (e) => call(autoAttendanceEndTime: e),
          );
  }

  CopyWith_Input_MeetingFilterAutoCommunionStartTime<TRes>
  get autoCommunionStartTime {
    final local$autoCommunionStartTime = _instance.autoCommunionStartTime;
    return local$autoCommunionStartTime == null
        ? CopyWith_Input_MeetingFilterAutoCommunionStartTime.stub(
            _then(_instance),
          )
        : CopyWith_Input_MeetingFilterAutoCommunionStartTime(
            local$autoCommunionStartTime,
            (e) => call(autoCommunionStartTime: e),
          );
  }

  CopyWith_Input_MeetingFilterAutoCommunionEndTime<TRes>
  get autoCommunionEndTime {
    final local$autoCommunionEndTime = _instance.autoCommunionEndTime;
    return local$autoCommunionEndTime == null
        ? CopyWith_Input_MeetingFilterAutoCommunionEndTime.stub(
            _then(_instance),
          )
        : CopyWith_Input_MeetingFilterAutoCommunionEndTime(
            local$autoCommunionEndTime,
            (e) => call(autoCommunionEndTime: e),
          );
  }

  CopyWith_Input_MeetingFilterAutoAttendanceRecordsServants<TRes>
  get autoAttendanceRecordsServants {
    final local$autoAttendanceRecordsServants =
        _instance.autoAttendanceRecordsServants;
    return local$autoAttendanceRecordsServants == null
        ? CopyWith_Input_MeetingFilterAutoAttendanceRecordsServants.stub(
            _then(_instance),
          )
        : CopyWith_Input_MeetingFilterAutoAttendanceRecordsServants(
            local$autoAttendanceRecordsServants,
            (e) => call(autoAttendanceRecordsServants: e),
          );
  }

  CopyWith_Input_GroupFilterInput<TRes> get group {
    final local$group = _instance.group;
    return local$group == null
        ? CopyWith_Input_GroupFilterInput.stub(_then(_instance))
        : CopyWith_Input_GroupFilterInput(local$group, (e) => call(group: e));
  }

  CopyWith_Input_ServiceFilterInput<TRes> get service {
    final local$service = _instance.service;
    return local$service == null
        ? CopyWith_Input_ServiceFilterInput.stub(_then(_instance))
        : CopyWith_Input_ServiceFilterInput(
            local$service,
            (e) => call(service: e),
          );
  }

  CopyWith_Input_StudyYearFilterInput<TRes> get studyYear {
    final local$studyYear = _instance.studyYear;
    return local$studyYear == null
        ? CopyWith_Input_StudyYearFilterInput.stub(_then(_instance))
        : CopyWith_Input_StudyYearFilterInput(
            local$studyYear,
            (e) => call(studyYear: e),
          );
  }

  CopyWith_Input_AttendanceRecordFilterInput<TRes> get attendanceRecords {
    final local$attendanceRecords = _instance.attendanceRecords;
    return local$attendanceRecords == null
        ? CopyWith_Input_AttendanceRecordFilterInput.stub(_then(_instance))
        : CopyWith_Input_AttendanceRecordFilterInput(
            local$attendanceRecords,
            (e) => call(attendanceRecords: e),
          );
  }

  CopyWith_Input_MeetingDayFilterInput<TRes> get days {
    final local$days = _instance.days;
    return local$days == null
        ? CopyWith_Input_MeetingDayFilterInput.stub(_then(_instance))
        : CopyWith_Input_MeetingDayFilterInput(
            local$days,
            (e) => call(days: e),
          );
  }

  CopyWith_Input_RosterEntryFilterInput<TRes> get rosterEntries {
    final local$rosterEntries = _instance.rosterEntries;
    return local$rosterEntries == null
        ? CopyWith_Input_RosterEntryFilterInput.stub(_then(_instance))
        : CopyWith_Input_RosterEntryFilterInput(
            local$rosterEntries,
            (e) => call(rosterEntries: e),
          );
  }

  CopyWith_Input_MeetingFilterServiceName<TRes> get serviceName {
    final local$serviceName = _instance.serviceName;
    return local$serviceName == null
        ? CopyWith_Input_MeetingFilterServiceName.stub(_then(_instance))
        : CopyWith_Input_MeetingFilterServiceName(
            local$serviceName,
            (e) => call(serviceName: e),
          );
  }

  CopyWith_Input_MeetingFilterGroupName<TRes> get groupName {
    final local$groupName = _instance.groupName;
    return local$groupName == null
        ? CopyWith_Input_MeetingFilterGroupName.stub(_then(_instance))
        : CopyWith_Input_MeetingFilterGroupName(
            local$groupName,
            (e) => call(groupName: e),
          );
  }

  CopyWith_Input_MeetingFilterStudyYearOrder<TRes> get studyYearOrder {
    final local$studyYearOrder = _instance.studyYearOrder;
    return local$studyYearOrder == null
        ? CopyWith_Input_MeetingFilterStudyYearOrder.stub(_then(_instance))
        : CopyWith_Input_MeetingFilterStudyYearOrder(
            local$studyYearOrder,
            (e) => call(studyYearOrder: e),
          );
  }
}

class _CopyWithStubImpl_Input_MeetingFilterInput<TRes>
    implements CopyWith_Input_MeetingFilterInput<TRes> {
  _CopyWithStubImpl_Input_MeetingFilterInput(this._res);

  TRes _res;

  call({
    List<Input_MeetingFilterInput>? and,
    List<Input_MeetingFilterInput>? or,
    List<Input_MeetingFilterInput>? not,
    Input_MeetingFilterId? id,
    Input_MeetingFilterName? name,
    Input_MeetingFilterServiceId? serviceId,
    Input_MeetingFilterServiceStudyYear? serviceStudyYear,
    Input_MeetingFilterServiceGender? serviceGender,
    Input_MeetingFilterGroupId? groupId,
    Input_MeetingFilterAudience? audience,
    Input_MeetingFilterIsArchived? isArchived,
    Input_MeetingFilterColor? color,
    Input_MeetingFilterShowKodasCheckbox? showKodasCheckbox,
    Input_MeetingFilterAutoAttendanceWeekday? autoAttendanceWeekday,
    Input_MeetingFilterAutoAttendanceStartTime? autoAttendanceStartTime,
    Input_MeetingFilterAutoAttendanceEndTime? autoAttendanceEndTime,
    Input_MeetingFilterAutoCommunionStartTime? autoCommunionStartTime,
    Input_MeetingFilterAutoCommunionEndTime? autoCommunionEndTime,
    Input_MeetingFilterAutoAttendanceRecordsServants?
    autoAttendanceRecordsServants,
    Input_GroupFilterInput? group,
    Input_ServiceFilterInput? service,
    Input_StudyYearFilterInput? studyYear,
    Input_AttendanceRecordFilterInput? attendanceRecords,
    Input_MeetingDayFilterInput? days,
    Input_RosterEntryFilterInput? rosterEntries,
    Input_MeetingFilterServiceName? serviceName,
    Input_MeetingFilterGroupName? groupName,
    Input_MeetingFilterStudyYearOrder? studyYearOrder,
  }) => _res;

  and(_fn) => _res;

  or(_fn) => _res;

  not(_fn) => _res;

  CopyWith_Input_MeetingFilterId<TRes> get id =>
      CopyWith_Input_MeetingFilterId.stub(_res);

  CopyWith_Input_MeetingFilterName<TRes> get name =>
      CopyWith_Input_MeetingFilterName.stub(_res);

  CopyWith_Input_MeetingFilterServiceId<TRes> get serviceId =>
      CopyWith_Input_MeetingFilterServiceId.stub(_res);

  CopyWith_Input_MeetingFilterServiceStudyYear<TRes> get serviceStudyYear =>
      CopyWith_Input_MeetingFilterServiceStudyYear.stub(_res);

  CopyWith_Input_MeetingFilterServiceGender<TRes> get serviceGender =>
      CopyWith_Input_MeetingFilterServiceGender.stub(_res);

  CopyWith_Input_MeetingFilterGroupId<TRes> get groupId =>
      CopyWith_Input_MeetingFilterGroupId.stub(_res);

  CopyWith_Input_MeetingFilterAudience<TRes> get audience =>
      CopyWith_Input_MeetingFilterAudience.stub(_res);

  CopyWith_Input_MeetingFilterIsArchived<TRes> get isArchived =>
      CopyWith_Input_MeetingFilterIsArchived.stub(_res);

  CopyWith_Input_MeetingFilterColor<TRes> get color =>
      CopyWith_Input_MeetingFilterColor.stub(_res);

  CopyWith_Input_MeetingFilterShowKodasCheckbox<TRes> get showKodasCheckbox =>
      CopyWith_Input_MeetingFilterShowKodasCheckbox.stub(_res);

  CopyWith_Input_MeetingFilterAutoAttendanceWeekday<TRes>
  get autoAttendanceWeekday =>
      CopyWith_Input_MeetingFilterAutoAttendanceWeekday.stub(_res);

  CopyWith_Input_MeetingFilterAutoAttendanceStartTime<TRes>
  get autoAttendanceStartTime =>
      CopyWith_Input_MeetingFilterAutoAttendanceStartTime.stub(_res);

  CopyWith_Input_MeetingFilterAutoAttendanceEndTime<TRes>
  get autoAttendanceEndTime =>
      CopyWith_Input_MeetingFilterAutoAttendanceEndTime.stub(_res);

  CopyWith_Input_MeetingFilterAutoCommunionStartTime<TRes>
  get autoCommunionStartTime =>
      CopyWith_Input_MeetingFilterAutoCommunionStartTime.stub(_res);

  CopyWith_Input_MeetingFilterAutoCommunionEndTime<TRes>
  get autoCommunionEndTime =>
      CopyWith_Input_MeetingFilterAutoCommunionEndTime.stub(_res);

  CopyWith_Input_MeetingFilterAutoAttendanceRecordsServants<TRes>
  get autoAttendanceRecordsServants =>
      CopyWith_Input_MeetingFilterAutoAttendanceRecordsServants.stub(_res);

  CopyWith_Input_GroupFilterInput<TRes> get group =>
      CopyWith_Input_GroupFilterInput.stub(_res);

  CopyWith_Input_ServiceFilterInput<TRes> get service =>
      CopyWith_Input_ServiceFilterInput.stub(_res);

  CopyWith_Input_StudyYearFilterInput<TRes> get studyYear =>
      CopyWith_Input_StudyYearFilterInput.stub(_res);

  CopyWith_Input_AttendanceRecordFilterInput<TRes> get attendanceRecords =>
      CopyWith_Input_AttendanceRecordFilterInput.stub(_res);

  CopyWith_Input_MeetingDayFilterInput<TRes> get days =>
      CopyWith_Input_MeetingDayFilterInput.stub(_res);

  CopyWith_Input_RosterEntryFilterInput<TRes> get rosterEntries =>
      CopyWith_Input_RosterEntryFilterInput.stub(_res);

  CopyWith_Input_MeetingFilterServiceName<TRes> get serviceName =>
      CopyWith_Input_MeetingFilterServiceName.stub(_res);

  CopyWith_Input_MeetingFilterGroupName<TRes> get groupName =>
      CopyWith_Input_MeetingFilterGroupName.stub(_res);

  CopyWith_Input_MeetingFilterStudyYearOrder<TRes> get studyYearOrder =>
      CopyWith_Input_MeetingFilterStudyYearOrder.stub(_res);
}

class Input_MeetingSortInput {
  factory Input_MeetingSortInput({
    Enum_SortOrder? order,
    required Enum_MeetingSortField field,
  }) => Input_MeetingSortInput._({
    if (order != null) r'order': order,
    r'field': field,
  });

  Input_MeetingSortInput._(this._$data);

  factory Input_MeetingSortInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('order')) {
      final l$order = data['order'];
      result$data['order'] = l$order == null
          ? null
          : fromJson_Enum_SortOrder((l$order as String));
    }
    final l$field = data['field'];
    result$data['field'] = fromJson_Enum_MeetingSortField((l$field as String));
    return Input_MeetingSortInput._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_SortOrder? get order => (_$data['order'] as Enum_SortOrder?);

  Enum_MeetingSortField get field => (_$data['field'] as Enum_MeetingSortField);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('order')) {
      final l$order = order;
      result$data['order'] = l$order == null
          ? null
          : toJson_Enum_SortOrder(l$order);
    }
    final l$field = field;
    result$data['field'] = toJson_Enum_MeetingSortField(l$field);
    return result$data;
  }

  CopyWith_Input_MeetingSortInput<Input_MeetingSortInput> get copyWith =>
      CopyWith_Input_MeetingSortInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_MeetingSortInput || runtimeType != other.runtimeType) {
      return false;
    }
    final l$order = order;
    final lOther$order = other.order;
    if (_$data.containsKey('order') != other._$data.containsKey('order')) {
      return false;
    }
    if (l$order != lOther$order) {
      return false;
    }
    final l$field = field;
    final lOther$field = other.field;
    if (l$field != lOther$field) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$order = order;
    final l$field = field;
    return Object.hashAll([
      _$data.containsKey('order') ? l$order : const {},
      l$field,
    ]);
  }
}

abstract class CopyWith_Input_MeetingSortInput<TRes> {
  factory CopyWith_Input_MeetingSortInput(
    Input_MeetingSortInput instance,
    TRes Function(Input_MeetingSortInput) then,
  ) = _CopyWithImpl_Input_MeetingSortInput;

  factory CopyWith_Input_MeetingSortInput.stub(TRes res) =
      _CopyWithStubImpl_Input_MeetingSortInput;

  TRes call({Enum_SortOrder? order, Enum_MeetingSortField? field});
}

class _CopyWithImpl_Input_MeetingSortInput<TRes>
    implements CopyWith_Input_MeetingSortInput<TRes> {
  _CopyWithImpl_Input_MeetingSortInput(this._instance, this._then);

  final Input_MeetingSortInput _instance;

  final TRes Function(Input_MeetingSortInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? order = _undefined, Object? field = _undefined}) => _then(
    Input_MeetingSortInput._({
      ..._instance._$data,
      if (order != _undefined) 'order': (order as Enum_SortOrder?),
      if (field != _undefined && field != null)
        'field': (field as Enum_MeetingSortField),
    }),
  );
}

class _CopyWithStubImpl_Input_MeetingSortInput<TRes>
    implements CopyWith_Input_MeetingSortInput<TRes> {
  _CopyWithStubImpl_Input_MeetingSortInput(this._res);

  TRes _res;

  call({Enum_SortOrder? order, Enum_MeetingSortField? field}) => _res;
}

class Input_UpdateAttendanceTimeInput {
  factory Input_UpdateAttendanceTimeInput({DateTime? datetime}) =>
      Input_UpdateAttendanceTimeInput._({
        if (datetime != null) r'datetime': datetime,
      });

  Input_UpdateAttendanceTimeInput._(this._$data);

  factory Input_UpdateAttendanceTimeInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('datetime')) {
      final l$datetime = data['datetime'];
      result$data['datetime'] = l$datetime == null
          ? null
          : tstzFromString(l$datetime);
    }
    return Input_UpdateAttendanceTimeInput._(result$data);
  }

  Map<String, dynamic> _$data;

  DateTime? get datetime => (_$data['datetime'] as DateTime?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('datetime')) {
      final l$datetime = datetime;
      result$data['datetime'] = l$datetime == null
          ? null
          : tstzToString(l$datetime);
    }
    return result$data;
  }

  CopyWith_Input_UpdateAttendanceTimeInput<Input_UpdateAttendanceTimeInput>
  get copyWith => CopyWith_Input_UpdateAttendanceTimeInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_UpdateAttendanceTimeInput ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$datetime = datetime;
    final lOther$datetime = other.datetime;
    if (_$data.containsKey('datetime') !=
        other._$data.containsKey('datetime')) {
      return false;
    }
    if (l$datetime != lOther$datetime) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$datetime = datetime;
    return Object.hashAll([
      _$data.containsKey('datetime') ? l$datetime : const {},
    ]);
  }
}

abstract class CopyWith_Input_UpdateAttendanceTimeInput<TRes> {
  factory CopyWith_Input_UpdateAttendanceTimeInput(
    Input_UpdateAttendanceTimeInput instance,
    TRes Function(Input_UpdateAttendanceTimeInput) then,
  ) = _CopyWithImpl_Input_UpdateAttendanceTimeInput;

  factory CopyWith_Input_UpdateAttendanceTimeInput.stub(TRes res) =
      _CopyWithStubImpl_Input_UpdateAttendanceTimeInput;

  TRes call({DateTime? datetime});
}

class _CopyWithImpl_Input_UpdateAttendanceTimeInput<TRes>
    implements CopyWith_Input_UpdateAttendanceTimeInput<TRes> {
  _CopyWithImpl_Input_UpdateAttendanceTimeInput(this._instance, this._then);

  final Input_UpdateAttendanceTimeInput _instance;

  final TRes Function(Input_UpdateAttendanceTimeInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? datetime = _undefined}) => _then(
    Input_UpdateAttendanceTimeInput._({
      ..._instance._$data,
      if (datetime != _undefined) 'datetime': (datetime as DateTime?),
    }),
  );
}

class _CopyWithStubImpl_Input_UpdateAttendanceTimeInput<TRes>
    implements CopyWith_Input_UpdateAttendanceTimeInput<TRes> {
  _CopyWithStubImpl_Input_UpdateAttendanceTimeInput(this._res);

  TRes _res;

  call({DateTime? datetime}) => _res;
}

class Input_MarkAttendanceInput {
  factory Input_MarkAttendanceInput({
    required String meetingId,
    required String personId,
    DateTime? datetime,
    bool? asServant,
  }) => Input_MarkAttendanceInput._({
    r'meetingId': meetingId,
    r'personId': personId,
    if (datetime != null) r'datetime': datetime,
    if (asServant != null) r'asServant': asServant,
  });

  Input_MarkAttendanceInput._(this._$data);

  factory Input_MarkAttendanceInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$meetingId = data['meetingId'];
    result$data['meetingId'] = (l$meetingId as String);
    final l$personId = data['personId'];
    result$data['personId'] = (l$personId as String);
    if (data.containsKey('datetime')) {
      final l$datetime = data['datetime'];
      result$data['datetime'] = l$datetime == null
          ? null
          : tstzFromString(l$datetime);
    }
    if (data.containsKey('asServant')) {
      final l$asServant = data['asServant'];
      result$data['asServant'] = (l$asServant as bool?);
    }
    return Input_MarkAttendanceInput._(result$data);
  }

  Map<String, dynamic> _$data;

  String get meetingId => (_$data['meetingId'] as String);

  String get personId => (_$data['personId'] as String);

  DateTime? get datetime => (_$data['datetime'] as DateTime?);

  bool? get asServant => (_$data['asServant'] as bool?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$meetingId = meetingId;
    result$data['meetingId'] = l$meetingId;
    final l$personId = personId;
    result$data['personId'] = l$personId;
    if (_$data.containsKey('datetime')) {
      final l$datetime = datetime;
      result$data['datetime'] = l$datetime == null
          ? null
          : tstzToString(l$datetime);
    }
    if (_$data.containsKey('asServant')) {
      final l$asServant = asServant;
      result$data['asServant'] = l$asServant;
    }
    return result$data;
  }

  CopyWith_Input_MarkAttendanceInput<Input_MarkAttendanceInput> get copyWith =>
      CopyWith_Input_MarkAttendanceInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_MarkAttendanceInput ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$meetingId = meetingId;
    final lOther$meetingId = other.meetingId;
    if (l$meetingId != lOther$meetingId) {
      return false;
    }
    final l$personId = personId;
    final lOther$personId = other.personId;
    if (l$personId != lOther$personId) {
      return false;
    }
    final l$datetime = datetime;
    final lOther$datetime = other.datetime;
    if (_$data.containsKey('datetime') !=
        other._$data.containsKey('datetime')) {
      return false;
    }
    if (l$datetime != lOther$datetime) {
      return false;
    }
    final l$asServant = asServant;
    final lOther$asServant = other.asServant;
    if (_$data.containsKey('asServant') !=
        other._$data.containsKey('asServant')) {
      return false;
    }
    if (l$asServant != lOther$asServant) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$meetingId = meetingId;
    final l$personId = personId;
    final l$datetime = datetime;
    final l$asServant = asServant;
    return Object.hashAll([
      l$meetingId,
      l$personId,
      _$data.containsKey('datetime') ? l$datetime : const {},
      _$data.containsKey('asServant') ? l$asServant : const {},
    ]);
  }
}

abstract class CopyWith_Input_MarkAttendanceInput<TRes> {
  factory CopyWith_Input_MarkAttendanceInput(
    Input_MarkAttendanceInput instance,
    TRes Function(Input_MarkAttendanceInput) then,
  ) = _CopyWithImpl_Input_MarkAttendanceInput;

  factory CopyWith_Input_MarkAttendanceInput.stub(TRes res) =
      _CopyWithStubImpl_Input_MarkAttendanceInput;

  TRes call({
    String? meetingId,
    String? personId,
    DateTime? datetime,
    bool? asServant,
  });
}

class _CopyWithImpl_Input_MarkAttendanceInput<TRes>
    implements CopyWith_Input_MarkAttendanceInput<TRes> {
  _CopyWithImpl_Input_MarkAttendanceInput(this._instance, this._then);

  final Input_MarkAttendanceInput _instance;

  final TRes Function(Input_MarkAttendanceInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? meetingId = _undefined,
    Object? personId = _undefined,
    Object? datetime = _undefined,
    Object? asServant = _undefined,
  }) => _then(
    Input_MarkAttendanceInput._({
      ..._instance._$data,
      if (meetingId != _undefined && meetingId != null)
        'meetingId': (meetingId as String),
      if (personId != _undefined && personId != null)
        'personId': (personId as String),
      if (datetime != _undefined) 'datetime': (datetime as DateTime?),
      if (asServant != _undefined) 'asServant': (asServant as bool?),
    }),
  );
}

class _CopyWithStubImpl_Input_MarkAttendanceInput<TRes>
    implements CopyWith_Input_MarkAttendanceInput<TRes> {
  _CopyWithStubImpl_Input_MarkAttendanceInput(this._res);

  TRes _res;

  call({
    String? meetingId,
    String? personId,
    DateTime? datetime,
    bool? asServant,
  }) => _res;
}

class Input_AttendanceRecordFilterTime {
  factory Input_AttendanceRecordFilterTime({
    bool? isNil,
    DateTime? eq,
    DateTime? notEq,
    List<DateTime>? $in,
    DateTime? lessThan,
    DateTime? greaterThan,
    DateTime? lessThanOrEqual,
    DateTime? greaterThanOrEqual,
    DateTime? isDistinctFrom,
    DateTime? isNotDistinctFrom,
  }) => Input_AttendanceRecordFilterTime._({
    if (isNil != null) r'isNil': isNil,
    if (eq != null) r'eq': eq,
    if (notEq != null) r'notEq': notEq,
    if ($in != null) r'in': $in,
    if (lessThan != null) r'lessThan': lessThan,
    if (greaterThan != null) r'greaterThan': greaterThan,
    if (lessThanOrEqual != null) r'lessThanOrEqual': lessThanOrEqual,
    if (greaterThanOrEqual != null) r'greaterThanOrEqual': greaterThanOrEqual,
    if (isDistinctFrom != null) r'isDistinctFrom': isDistinctFrom,
    if (isNotDistinctFrom != null) r'isNotDistinctFrom': isNotDistinctFrom,
  });

  Input_AttendanceRecordFilterTime._(this._$data);

  factory Input_AttendanceRecordFilterTime.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('isNil')) {
      final l$isNil = data['isNil'];
      result$data['isNil'] = (l$isNil as bool?);
    }
    if (data.containsKey('eq')) {
      final l$eq = data['eq'];
      result$data['eq'] = l$eq == null ? null : tstzFromString(l$eq);
    }
    if (data.containsKey('notEq')) {
      final l$notEq = data['notEq'];
      result$data['notEq'] = l$notEq == null ? null : tstzFromString(l$notEq);
    }
    if (data.containsKey('in')) {
      final l$$in = data['in'];
      result$data['in'] = (l$$in as List<dynamic>?)
          ?.map((e) => tstzFromString(e))
          .toList();
    }
    if (data.containsKey('lessThan')) {
      final l$lessThan = data['lessThan'];
      result$data['lessThan'] = l$lessThan == null
          ? null
          : tstzFromString(l$lessThan);
    }
    if (data.containsKey('greaterThan')) {
      final l$greaterThan = data['greaterThan'];
      result$data['greaterThan'] = l$greaterThan == null
          ? null
          : tstzFromString(l$greaterThan);
    }
    if (data.containsKey('lessThanOrEqual')) {
      final l$lessThanOrEqual = data['lessThanOrEqual'];
      result$data['lessThanOrEqual'] = l$lessThanOrEqual == null
          ? null
          : tstzFromString(l$lessThanOrEqual);
    }
    if (data.containsKey('greaterThanOrEqual')) {
      final l$greaterThanOrEqual = data['greaterThanOrEqual'];
      result$data['greaterThanOrEqual'] = l$greaterThanOrEqual == null
          ? null
          : tstzFromString(l$greaterThanOrEqual);
    }
    if (data.containsKey('isDistinctFrom')) {
      final l$isDistinctFrom = data['isDistinctFrom'];
      result$data['isDistinctFrom'] = l$isDistinctFrom == null
          ? null
          : tstzFromString(l$isDistinctFrom);
    }
    if (data.containsKey('isNotDistinctFrom')) {
      final l$isNotDistinctFrom = data['isNotDistinctFrom'];
      result$data['isNotDistinctFrom'] = l$isNotDistinctFrom == null
          ? null
          : tstzFromString(l$isNotDistinctFrom);
    }
    return Input_AttendanceRecordFilterTime._(result$data);
  }

  Map<String, dynamic> _$data;

  bool? get isNil => (_$data['isNil'] as bool?);

  DateTime? get eq => (_$data['eq'] as DateTime?);

  DateTime? get notEq => (_$data['notEq'] as DateTime?);

  List<DateTime>? get $in => (_$data['in'] as List<DateTime>?);

  DateTime? get lessThan => (_$data['lessThan'] as DateTime?);

  DateTime? get greaterThan => (_$data['greaterThan'] as DateTime?);

  DateTime? get lessThanOrEqual => (_$data['lessThanOrEqual'] as DateTime?);

  DateTime? get greaterThanOrEqual =>
      (_$data['greaterThanOrEqual'] as DateTime?);

  DateTime? get isDistinctFrom => (_$data['isDistinctFrom'] as DateTime?);

  DateTime? get isNotDistinctFrom => (_$data['isNotDistinctFrom'] as DateTime?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('isNil')) {
      final l$isNil = isNil;
      result$data['isNil'] = l$isNil;
    }
    if (_$data.containsKey('eq')) {
      final l$eq = eq;
      result$data['eq'] = l$eq == null ? null : tstzToString(l$eq);
    }
    if (_$data.containsKey('notEq')) {
      final l$notEq = notEq;
      result$data['notEq'] = l$notEq == null ? null : tstzToString(l$notEq);
    }
    if (_$data.containsKey('in')) {
      final l$$in = $in;
      result$data['in'] = l$$in?.map((e) => tstzToString(e)).toList();
    }
    if (_$data.containsKey('lessThan')) {
      final l$lessThan = lessThan;
      result$data['lessThan'] = l$lessThan == null
          ? null
          : tstzToString(l$lessThan);
    }
    if (_$data.containsKey('greaterThan')) {
      final l$greaterThan = greaterThan;
      result$data['greaterThan'] = l$greaterThan == null
          ? null
          : tstzToString(l$greaterThan);
    }
    if (_$data.containsKey('lessThanOrEqual')) {
      final l$lessThanOrEqual = lessThanOrEqual;
      result$data['lessThanOrEqual'] = l$lessThanOrEqual == null
          ? null
          : tstzToString(l$lessThanOrEqual);
    }
    if (_$data.containsKey('greaterThanOrEqual')) {
      final l$greaterThanOrEqual = greaterThanOrEqual;
      result$data['greaterThanOrEqual'] = l$greaterThanOrEqual == null
          ? null
          : tstzToString(l$greaterThanOrEqual);
    }
    if (_$data.containsKey('isDistinctFrom')) {
      final l$isDistinctFrom = isDistinctFrom;
      result$data['isDistinctFrom'] = l$isDistinctFrom == null
          ? null
          : tstzToString(l$isDistinctFrom);
    }
    if (_$data.containsKey('isNotDistinctFrom')) {
      final l$isNotDistinctFrom = isNotDistinctFrom;
      result$data['isNotDistinctFrom'] = l$isNotDistinctFrom == null
          ? null
          : tstzToString(l$isNotDistinctFrom);
    }
    return result$data;
  }

  CopyWith_Input_AttendanceRecordFilterTime<Input_AttendanceRecordFilterTime>
  get copyWith => CopyWith_Input_AttendanceRecordFilterTime(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_AttendanceRecordFilterTime ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$isNil = isNil;
    final lOther$isNil = other.isNil;
    if (_$data.containsKey('isNil') != other._$data.containsKey('isNil')) {
      return false;
    }
    if (l$isNil != lOther$isNil) {
      return false;
    }
    final l$eq = eq;
    final lOther$eq = other.eq;
    if (_$data.containsKey('eq') != other._$data.containsKey('eq')) {
      return false;
    }
    if (l$eq != lOther$eq) {
      return false;
    }
    final l$notEq = notEq;
    final lOther$notEq = other.notEq;
    if (_$data.containsKey('notEq') != other._$data.containsKey('notEq')) {
      return false;
    }
    if (l$notEq != lOther$notEq) {
      return false;
    }
    final l$$in = $in;
    final lOther$$in = other.$in;
    if (_$data.containsKey('in') != other._$data.containsKey('in')) {
      return false;
    }
    if (l$$in != null && lOther$$in != null) {
      if (l$$in.length != lOther$$in.length) {
        return false;
      }
      for (int i = 0; i < l$$in.length; i++) {
        final l$$in$entry = l$$in[i];
        final lOther$$in$entry = lOther$$in[i];
        if (l$$in$entry != lOther$$in$entry) {
          return false;
        }
      }
    } else if (l$$in != lOther$$in) {
      return false;
    }
    final l$lessThan = lessThan;
    final lOther$lessThan = other.lessThan;
    if (_$data.containsKey('lessThan') !=
        other._$data.containsKey('lessThan')) {
      return false;
    }
    if (l$lessThan != lOther$lessThan) {
      return false;
    }
    final l$greaterThan = greaterThan;
    final lOther$greaterThan = other.greaterThan;
    if (_$data.containsKey('greaterThan') !=
        other._$data.containsKey('greaterThan')) {
      return false;
    }
    if (l$greaterThan != lOther$greaterThan) {
      return false;
    }
    final l$lessThanOrEqual = lessThanOrEqual;
    final lOther$lessThanOrEqual = other.lessThanOrEqual;
    if (_$data.containsKey('lessThanOrEqual') !=
        other._$data.containsKey('lessThanOrEqual')) {
      return false;
    }
    if (l$lessThanOrEqual != lOther$lessThanOrEqual) {
      return false;
    }
    final l$greaterThanOrEqual = greaterThanOrEqual;
    final lOther$greaterThanOrEqual = other.greaterThanOrEqual;
    if (_$data.containsKey('greaterThanOrEqual') !=
        other._$data.containsKey('greaterThanOrEqual')) {
      return false;
    }
    if (l$greaterThanOrEqual != lOther$greaterThanOrEqual) {
      return false;
    }
    final l$isDistinctFrom = isDistinctFrom;
    final lOther$isDistinctFrom = other.isDistinctFrom;
    if (_$data.containsKey('isDistinctFrom') !=
        other._$data.containsKey('isDistinctFrom')) {
      return false;
    }
    if (l$isDistinctFrom != lOther$isDistinctFrom) {
      return false;
    }
    final l$isNotDistinctFrom = isNotDistinctFrom;
    final lOther$isNotDistinctFrom = other.isNotDistinctFrom;
    if (_$data.containsKey('isNotDistinctFrom') !=
        other._$data.containsKey('isNotDistinctFrom')) {
      return false;
    }
    if (l$isNotDistinctFrom != lOther$isNotDistinctFrom) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$isNil = isNil;
    final l$eq = eq;
    final l$notEq = notEq;
    final l$$in = $in;
    final l$lessThan = lessThan;
    final l$greaterThan = greaterThan;
    final l$lessThanOrEqual = lessThanOrEqual;
    final l$greaterThanOrEqual = greaterThanOrEqual;
    final l$isDistinctFrom = isDistinctFrom;
    final l$isNotDistinctFrom = isNotDistinctFrom;
    return Object.hashAll([
      _$data.containsKey('isNil') ? l$isNil : const {},
      _$data.containsKey('eq') ? l$eq : const {},
      _$data.containsKey('notEq') ? l$notEq : const {},
      _$data.containsKey('in')
          ? l$$in == null
                ? null
                : Object.hashAll(l$$in.map((v) => v))
          : const {},
      _$data.containsKey('lessThan') ? l$lessThan : const {},
      _$data.containsKey('greaterThan') ? l$greaterThan : const {},
      _$data.containsKey('lessThanOrEqual') ? l$lessThanOrEqual : const {},
      _$data.containsKey('greaterThanOrEqual')
          ? l$greaterThanOrEqual
          : const {},
      _$data.containsKey('isDistinctFrom') ? l$isDistinctFrom : const {},
      _$data.containsKey('isNotDistinctFrom') ? l$isNotDistinctFrom : const {},
    ]);
  }
}

abstract class CopyWith_Input_AttendanceRecordFilterTime<TRes> {
  factory CopyWith_Input_AttendanceRecordFilterTime(
    Input_AttendanceRecordFilterTime instance,
    TRes Function(Input_AttendanceRecordFilterTime) then,
  ) = _CopyWithImpl_Input_AttendanceRecordFilterTime;

  factory CopyWith_Input_AttendanceRecordFilterTime.stub(TRes res) =
      _CopyWithStubImpl_Input_AttendanceRecordFilterTime;

  TRes call({
    bool? isNil,
    DateTime? eq,
    DateTime? notEq,
    List<DateTime>? $in,
    DateTime? lessThan,
    DateTime? greaterThan,
    DateTime? lessThanOrEqual,
    DateTime? greaterThanOrEqual,
    DateTime? isDistinctFrom,
    DateTime? isNotDistinctFrom,
  });
}

class _CopyWithImpl_Input_AttendanceRecordFilterTime<TRes>
    implements CopyWith_Input_AttendanceRecordFilterTime<TRes> {
  _CopyWithImpl_Input_AttendanceRecordFilterTime(this._instance, this._then);

  final Input_AttendanceRecordFilterTime _instance;

  final TRes Function(Input_AttendanceRecordFilterTime) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? isNil = _undefined,
    Object? eq = _undefined,
    Object? notEq = _undefined,
    Object? $in = _undefined,
    Object? lessThan = _undefined,
    Object? greaterThan = _undefined,
    Object? lessThanOrEqual = _undefined,
    Object? greaterThanOrEqual = _undefined,
    Object? isDistinctFrom = _undefined,
    Object? isNotDistinctFrom = _undefined,
  }) => _then(
    Input_AttendanceRecordFilterTime._({
      ..._instance._$data,
      if (isNil != _undefined) 'isNil': (isNil as bool?),
      if (eq != _undefined) 'eq': (eq as DateTime?),
      if (notEq != _undefined) 'notEq': (notEq as DateTime?),
      if ($in != _undefined) 'in': ($in as List<DateTime>?),
      if (lessThan != _undefined) 'lessThan': (lessThan as DateTime?),
      if (greaterThan != _undefined) 'greaterThan': (greaterThan as DateTime?),
      if (lessThanOrEqual != _undefined)
        'lessThanOrEqual': (lessThanOrEqual as DateTime?),
      if (greaterThanOrEqual != _undefined)
        'greaterThanOrEqual': (greaterThanOrEqual as DateTime?),
      if (isDistinctFrom != _undefined)
        'isDistinctFrom': (isDistinctFrom as DateTime?),
      if (isNotDistinctFrom != _undefined)
        'isNotDistinctFrom': (isNotDistinctFrom as DateTime?),
    }),
  );
}

class _CopyWithStubImpl_Input_AttendanceRecordFilterTime<TRes>
    implements CopyWith_Input_AttendanceRecordFilterTime<TRes> {
  _CopyWithStubImpl_Input_AttendanceRecordFilterTime(this._res);

  TRes _res;

  call({
    bool? isNil,
    DateTime? eq,
    DateTime? notEq,
    List<DateTime>? $in,
    DateTime? lessThan,
    DateTime? greaterThan,
    DateTime? lessThanOrEqual,
    DateTime? greaterThanOrEqual,
    DateTime? isDistinctFrom,
    DateTime? isNotDistinctFrom,
  }) => _res;
}

class Input_AttendanceRecordFilterRecordedByUserName {
  factory Input_AttendanceRecordFilterRecordedByUserName({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String?>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? contains,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
    String? stringEndsWith,
    String? stringStartsWith,
    String? like,
    String? ilike,
  }) => Input_AttendanceRecordFilterRecordedByUserName._({
    if (isNil != null) r'isNil': isNil,
    if (eq != null) r'eq': eq,
    if (notEq != null) r'notEq': notEq,
    if ($in != null) r'in': $in,
    if (lessThan != null) r'lessThan': lessThan,
    if (greaterThan != null) r'greaterThan': greaterThan,
    if (lessThanOrEqual != null) r'lessThanOrEqual': lessThanOrEqual,
    if (greaterThanOrEqual != null) r'greaterThanOrEqual': greaterThanOrEqual,
    if (contains != null) r'contains': contains,
    if (isDistinctFrom != null) r'isDistinctFrom': isDistinctFrom,
    if (isNotDistinctFrom != null) r'isNotDistinctFrom': isNotDistinctFrom,
    if (stringEndsWith != null) r'stringEndsWith': stringEndsWith,
    if (stringStartsWith != null) r'stringStartsWith': stringStartsWith,
    if (like != null) r'like': like,
    if (ilike != null) r'ilike': ilike,
  });

  Input_AttendanceRecordFilterRecordedByUserName._(this._$data);

  factory Input_AttendanceRecordFilterRecordedByUserName.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('isNil')) {
      final l$isNil = data['isNil'];
      result$data['isNil'] = (l$isNil as bool?);
    }
    if (data.containsKey('eq')) {
      final l$eq = data['eq'];
      result$data['eq'] = (l$eq as String?);
    }
    if (data.containsKey('notEq')) {
      final l$notEq = data['notEq'];
      result$data['notEq'] = (l$notEq as String?);
    }
    if (data.containsKey('in')) {
      final l$$in = data['in'];
      result$data['in'] = (l$$in as List<dynamic>?)
          ?.map((e) => (e as String?))
          .toList();
    }
    if (data.containsKey('lessThan')) {
      final l$lessThan = data['lessThan'];
      result$data['lessThan'] = (l$lessThan as String?);
    }
    if (data.containsKey('greaterThan')) {
      final l$greaterThan = data['greaterThan'];
      result$data['greaterThan'] = (l$greaterThan as String?);
    }
    if (data.containsKey('lessThanOrEqual')) {
      final l$lessThanOrEqual = data['lessThanOrEqual'];
      result$data['lessThanOrEqual'] = (l$lessThanOrEqual as String?);
    }
    if (data.containsKey('greaterThanOrEqual')) {
      final l$greaterThanOrEqual = data['greaterThanOrEqual'];
      result$data['greaterThanOrEqual'] = (l$greaterThanOrEqual as String?);
    }
    if (data.containsKey('contains')) {
      final l$contains = data['contains'];
      result$data['contains'] = (l$contains as String?);
    }
    if (data.containsKey('isDistinctFrom')) {
      final l$isDistinctFrom = data['isDistinctFrom'];
      result$data['isDistinctFrom'] = (l$isDistinctFrom as String?);
    }
    if (data.containsKey('isNotDistinctFrom')) {
      final l$isNotDistinctFrom = data['isNotDistinctFrom'];
      result$data['isNotDistinctFrom'] = (l$isNotDistinctFrom as String?);
    }
    if (data.containsKey('stringEndsWith')) {
      final l$stringEndsWith = data['stringEndsWith'];
      result$data['stringEndsWith'] = (l$stringEndsWith as String?);
    }
    if (data.containsKey('stringStartsWith')) {
      final l$stringStartsWith = data['stringStartsWith'];
      result$data['stringStartsWith'] = (l$stringStartsWith as String?);
    }
    if (data.containsKey('like')) {
      final l$like = data['like'];
      result$data['like'] = (l$like as String?);
    }
    if (data.containsKey('ilike')) {
      final l$ilike = data['ilike'];
      result$data['ilike'] = (l$ilike as String?);
    }
    return Input_AttendanceRecordFilterRecordedByUserName._(result$data);
  }

  Map<String, dynamic> _$data;

  bool? get isNil => (_$data['isNil'] as bool?);

  String? get eq => (_$data['eq'] as String?);

  String? get notEq => (_$data['notEq'] as String?);

  List<String?>? get $in => (_$data['in'] as List<String?>?);

  String? get lessThan => (_$data['lessThan'] as String?);

  String? get greaterThan => (_$data['greaterThan'] as String?);

  String? get lessThanOrEqual => (_$data['lessThanOrEqual'] as String?);

  String? get greaterThanOrEqual => (_$data['greaterThanOrEqual'] as String?);

  String? get contains => (_$data['contains'] as String?);

  String? get isDistinctFrom => (_$data['isDistinctFrom'] as String?);

  String? get isNotDistinctFrom => (_$data['isNotDistinctFrom'] as String?);

  String? get stringEndsWith => (_$data['stringEndsWith'] as String?);

  String? get stringStartsWith => (_$data['stringStartsWith'] as String?);

  String? get like => (_$data['like'] as String?);

  String? get ilike => (_$data['ilike'] as String?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('isNil')) {
      final l$isNil = isNil;
      result$data['isNil'] = l$isNil;
    }
    if (_$data.containsKey('eq')) {
      final l$eq = eq;
      result$data['eq'] = l$eq;
    }
    if (_$data.containsKey('notEq')) {
      final l$notEq = notEq;
      result$data['notEq'] = l$notEq;
    }
    if (_$data.containsKey('in')) {
      final l$$in = $in;
      result$data['in'] = l$$in?.map((e) => e).toList();
    }
    if (_$data.containsKey('lessThan')) {
      final l$lessThan = lessThan;
      result$data['lessThan'] = l$lessThan;
    }
    if (_$data.containsKey('greaterThan')) {
      final l$greaterThan = greaterThan;
      result$data['greaterThan'] = l$greaterThan;
    }
    if (_$data.containsKey('lessThanOrEqual')) {
      final l$lessThanOrEqual = lessThanOrEqual;
      result$data['lessThanOrEqual'] = l$lessThanOrEqual;
    }
    if (_$data.containsKey('greaterThanOrEqual')) {
      final l$greaterThanOrEqual = greaterThanOrEqual;
      result$data['greaterThanOrEqual'] = l$greaterThanOrEqual;
    }
    if (_$data.containsKey('contains')) {
      final l$contains = contains;
      result$data['contains'] = l$contains;
    }
    if (_$data.containsKey('isDistinctFrom')) {
      final l$isDistinctFrom = isDistinctFrom;
      result$data['isDistinctFrom'] = l$isDistinctFrom;
    }
    if (_$data.containsKey('isNotDistinctFrom')) {
      final l$isNotDistinctFrom = isNotDistinctFrom;
      result$data['isNotDistinctFrom'] = l$isNotDistinctFrom;
    }
    if (_$data.containsKey('stringEndsWith')) {
      final l$stringEndsWith = stringEndsWith;
      result$data['stringEndsWith'] = l$stringEndsWith;
    }
    if (_$data.containsKey('stringStartsWith')) {
      final l$stringStartsWith = stringStartsWith;
      result$data['stringStartsWith'] = l$stringStartsWith;
    }
    if (_$data.containsKey('like')) {
      final l$like = like;
      result$data['like'] = l$like;
    }
    if (_$data.containsKey('ilike')) {
      final l$ilike = ilike;
      result$data['ilike'] = l$ilike;
    }
    return result$data;
  }

  CopyWith_Input_AttendanceRecordFilterRecordedByUserName<
    Input_AttendanceRecordFilterRecordedByUserName
  >
  get copyWith =>
      CopyWith_Input_AttendanceRecordFilterRecordedByUserName(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_AttendanceRecordFilterRecordedByUserName ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$isNil = isNil;
    final lOther$isNil = other.isNil;
    if (_$data.containsKey('isNil') != other._$data.containsKey('isNil')) {
      return false;
    }
    if (l$isNil != lOther$isNil) {
      return false;
    }
    final l$eq = eq;
    final lOther$eq = other.eq;
    if (_$data.containsKey('eq') != other._$data.containsKey('eq')) {
      return false;
    }
    if (l$eq != lOther$eq) {
      return false;
    }
    final l$notEq = notEq;
    final lOther$notEq = other.notEq;
    if (_$data.containsKey('notEq') != other._$data.containsKey('notEq')) {
      return false;
    }
    if (l$notEq != lOther$notEq) {
      return false;
    }
    final l$$in = $in;
    final lOther$$in = other.$in;
    if (_$data.containsKey('in') != other._$data.containsKey('in')) {
      return false;
    }
    if (l$$in != null && lOther$$in != null) {
      if (l$$in.length != lOther$$in.length) {
        return false;
      }
      for (int i = 0; i < l$$in.length; i++) {
        final l$$in$entry = l$$in[i];
        final lOther$$in$entry = lOther$$in[i];
        if (l$$in$entry != lOther$$in$entry) {
          return false;
        }
      }
    } else if (l$$in != lOther$$in) {
      return false;
    }
    final l$lessThan = lessThan;
    final lOther$lessThan = other.lessThan;
    if (_$data.containsKey('lessThan') !=
        other._$data.containsKey('lessThan')) {
      return false;
    }
    if (l$lessThan != lOther$lessThan) {
      return false;
    }
    final l$greaterThan = greaterThan;
    final lOther$greaterThan = other.greaterThan;
    if (_$data.containsKey('greaterThan') !=
        other._$data.containsKey('greaterThan')) {
      return false;
    }
    if (l$greaterThan != lOther$greaterThan) {
      return false;
    }
    final l$lessThanOrEqual = lessThanOrEqual;
    final lOther$lessThanOrEqual = other.lessThanOrEqual;
    if (_$data.containsKey('lessThanOrEqual') !=
        other._$data.containsKey('lessThanOrEqual')) {
      return false;
    }
    if (l$lessThanOrEqual != lOther$lessThanOrEqual) {
      return false;
    }
    final l$greaterThanOrEqual = greaterThanOrEqual;
    final lOther$greaterThanOrEqual = other.greaterThanOrEqual;
    if (_$data.containsKey('greaterThanOrEqual') !=
        other._$data.containsKey('greaterThanOrEqual')) {
      return false;
    }
    if (l$greaterThanOrEqual != lOther$greaterThanOrEqual) {
      return false;
    }
    final l$contains = contains;
    final lOther$contains = other.contains;
    if (_$data.containsKey('contains') !=
        other._$data.containsKey('contains')) {
      return false;
    }
    if (l$contains != lOther$contains) {
      return false;
    }
    final l$isDistinctFrom = isDistinctFrom;
    final lOther$isDistinctFrom = other.isDistinctFrom;
    if (_$data.containsKey('isDistinctFrom') !=
        other._$data.containsKey('isDistinctFrom')) {
      return false;
    }
    if (l$isDistinctFrom != lOther$isDistinctFrom) {
      return false;
    }
    final l$isNotDistinctFrom = isNotDistinctFrom;
    final lOther$isNotDistinctFrom = other.isNotDistinctFrom;
    if (_$data.containsKey('isNotDistinctFrom') !=
        other._$data.containsKey('isNotDistinctFrom')) {
      return false;
    }
    if (l$isNotDistinctFrom != lOther$isNotDistinctFrom) {
      return false;
    }
    final l$stringEndsWith = stringEndsWith;
    final lOther$stringEndsWith = other.stringEndsWith;
    if (_$data.containsKey('stringEndsWith') !=
        other._$data.containsKey('stringEndsWith')) {
      return false;
    }
    if (l$stringEndsWith != lOther$stringEndsWith) {
      return false;
    }
    final l$stringStartsWith = stringStartsWith;
    final lOther$stringStartsWith = other.stringStartsWith;
    if (_$data.containsKey('stringStartsWith') !=
        other._$data.containsKey('stringStartsWith')) {
      return false;
    }
    if (l$stringStartsWith != lOther$stringStartsWith) {
      return false;
    }
    final l$like = like;
    final lOther$like = other.like;
    if (_$data.containsKey('like') != other._$data.containsKey('like')) {
      return false;
    }
    if (l$like != lOther$like) {
      return false;
    }
    final l$ilike = ilike;
    final lOther$ilike = other.ilike;
    if (_$data.containsKey('ilike') != other._$data.containsKey('ilike')) {
      return false;
    }
    if (l$ilike != lOther$ilike) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$isNil = isNil;
    final l$eq = eq;
    final l$notEq = notEq;
    final l$$in = $in;
    final l$lessThan = lessThan;
    final l$greaterThan = greaterThan;
    final l$lessThanOrEqual = lessThanOrEqual;
    final l$greaterThanOrEqual = greaterThanOrEqual;
    final l$contains = contains;
    final l$isDistinctFrom = isDistinctFrom;
    final l$isNotDistinctFrom = isNotDistinctFrom;
    final l$stringEndsWith = stringEndsWith;
    final l$stringStartsWith = stringStartsWith;
    final l$like = like;
    final l$ilike = ilike;
    return Object.hashAll([
      _$data.containsKey('isNil') ? l$isNil : const {},
      _$data.containsKey('eq') ? l$eq : const {},
      _$data.containsKey('notEq') ? l$notEq : const {},
      _$data.containsKey('in')
          ? l$$in == null
                ? null
                : Object.hashAll(l$$in.map((v) => v))
          : const {},
      _$data.containsKey('lessThan') ? l$lessThan : const {},
      _$data.containsKey('greaterThan') ? l$greaterThan : const {},
      _$data.containsKey('lessThanOrEqual') ? l$lessThanOrEqual : const {},
      _$data.containsKey('greaterThanOrEqual')
          ? l$greaterThanOrEqual
          : const {},
      _$data.containsKey('contains') ? l$contains : const {},
      _$data.containsKey('isDistinctFrom') ? l$isDistinctFrom : const {},
      _$data.containsKey('isNotDistinctFrom') ? l$isNotDistinctFrom : const {},
      _$data.containsKey('stringEndsWith') ? l$stringEndsWith : const {},
      _$data.containsKey('stringStartsWith') ? l$stringStartsWith : const {},
      _$data.containsKey('like') ? l$like : const {},
      _$data.containsKey('ilike') ? l$ilike : const {},
    ]);
  }
}

abstract class CopyWith_Input_AttendanceRecordFilterRecordedByUserName<TRes> {
  factory CopyWith_Input_AttendanceRecordFilterRecordedByUserName(
    Input_AttendanceRecordFilterRecordedByUserName instance,
    TRes Function(Input_AttendanceRecordFilterRecordedByUserName) then,
  ) = _CopyWithImpl_Input_AttendanceRecordFilterRecordedByUserName;

  factory CopyWith_Input_AttendanceRecordFilterRecordedByUserName.stub(
    TRes res,
  ) = _CopyWithStubImpl_Input_AttendanceRecordFilterRecordedByUserName;

  TRes call({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String?>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? contains,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
    String? stringEndsWith,
    String? stringStartsWith,
    String? like,
    String? ilike,
  });
}

class _CopyWithImpl_Input_AttendanceRecordFilterRecordedByUserName<TRes>
    implements CopyWith_Input_AttendanceRecordFilterRecordedByUserName<TRes> {
  _CopyWithImpl_Input_AttendanceRecordFilterRecordedByUserName(
    this._instance,
    this._then,
  );

  final Input_AttendanceRecordFilterRecordedByUserName _instance;

  final TRes Function(Input_AttendanceRecordFilterRecordedByUserName) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? isNil = _undefined,
    Object? eq = _undefined,
    Object? notEq = _undefined,
    Object? $in = _undefined,
    Object? lessThan = _undefined,
    Object? greaterThan = _undefined,
    Object? lessThanOrEqual = _undefined,
    Object? greaterThanOrEqual = _undefined,
    Object? contains = _undefined,
    Object? isDistinctFrom = _undefined,
    Object? isNotDistinctFrom = _undefined,
    Object? stringEndsWith = _undefined,
    Object? stringStartsWith = _undefined,
    Object? like = _undefined,
    Object? ilike = _undefined,
  }) => _then(
    Input_AttendanceRecordFilterRecordedByUserName._({
      ..._instance._$data,
      if (isNil != _undefined) 'isNil': (isNil as bool?),
      if (eq != _undefined) 'eq': (eq as String?),
      if (notEq != _undefined) 'notEq': (notEq as String?),
      if ($in != _undefined) 'in': ($in as List<String?>?),
      if (lessThan != _undefined) 'lessThan': (lessThan as String?),
      if (greaterThan != _undefined) 'greaterThan': (greaterThan as String?),
      if (lessThanOrEqual != _undefined)
        'lessThanOrEqual': (lessThanOrEqual as String?),
      if (greaterThanOrEqual != _undefined)
        'greaterThanOrEqual': (greaterThanOrEqual as String?),
      if (contains != _undefined) 'contains': (contains as String?),
      if (isDistinctFrom != _undefined)
        'isDistinctFrom': (isDistinctFrom as String?),
      if (isNotDistinctFrom != _undefined)
        'isNotDistinctFrom': (isNotDistinctFrom as String?),
      if (stringEndsWith != _undefined)
        'stringEndsWith': (stringEndsWith as String?),
      if (stringStartsWith != _undefined)
        'stringStartsWith': (stringStartsWith as String?),
      if (like != _undefined) 'like': (like as String?),
      if (ilike != _undefined) 'ilike': (ilike as String?),
    }),
  );
}

class _CopyWithStubImpl_Input_AttendanceRecordFilterRecordedByUserName<TRes>
    implements CopyWith_Input_AttendanceRecordFilterRecordedByUserName<TRes> {
  _CopyWithStubImpl_Input_AttendanceRecordFilterRecordedByUserName(this._res);

  TRes _res;

  call({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String?>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? contains,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
    String? stringEndsWith,
    String? stringStartsWith,
    String? like,
    String? ilike,
  }) => _res;
}

class Input_AttendanceRecordFilterPersonName {
  factory Input_AttendanceRecordFilterPersonName({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String?>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? contains,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
    String? stringEndsWith,
    String? stringStartsWith,
    String? like,
    String? ilike,
  }) => Input_AttendanceRecordFilterPersonName._({
    if (isNil != null) r'isNil': isNil,
    if (eq != null) r'eq': eq,
    if (notEq != null) r'notEq': notEq,
    if ($in != null) r'in': $in,
    if (lessThan != null) r'lessThan': lessThan,
    if (greaterThan != null) r'greaterThan': greaterThan,
    if (lessThanOrEqual != null) r'lessThanOrEqual': lessThanOrEqual,
    if (greaterThanOrEqual != null) r'greaterThanOrEqual': greaterThanOrEqual,
    if (contains != null) r'contains': contains,
    if (isDistinctFrom != null) r'isDistinctFrom': isDistinctFrom,
    if (isNotDistinctFrom != null) r'isNotDistinctFrom': isNotDistinctFrom,
    if (stringEndsWith != null) r'stringEndsWith': stringEndsWith,
    if (stringStartsWith != null) r'stringStartsWith': stringStartsWith,
    if (like != null) r'like': like,
    if (ilike != null) r'ilike': ilike,
  });

  Input_AttendanceRecordFilterPersonName._(this._$data);

  factory Input_AttendanceRecordFilterPersonName.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('isNil')) {
      final l$isNil = data['isNil'];
      result$data['isNil'] = (l$isNil as bool?);
    }
    if (data.containsKey('eq')) {
      final l$eq = data['eq'];
      result$data['eq'] = (l$eq as String?);
    }
    if (data.containsKey('notEq')) {
      final l$notEq = data['notEq'];
      result$data['notEq'] = (l$notEq as String?);
    }
    if (data.containsKey('in')) {
      final l$$in = data['in'];
      result$data['in'] = (l$$in as List<dynamic>?)
          ?.map((e) => (e as String?))
          .toList();
    }
    if (data.containsKey('lessThan')) {
      final l$lessThan = data['lessThan'];
      result$data['lessThan'] = (l$lessThan as String?);
    }
    if (data.containsKey('greaterThan')) {
      final l$greaterThan = data['greaterThan'];
      result$data['greaterThan'] = (l$greaterThan as String?);
    }
    if (data.containsKey('lessThanOrEqual')) {
      final l$lessThanOrEqual = data['lessThanOrEqual'];
      result$data['lessThanOrEqual'] = (l$lessThanOrEqual as String?);
    }
    if (data.containsKey('greaterThanOrEqual')) {
      final l$greaterThanOrEqual = data['greaterThanOrEqual'];
      result$data['greaterThanOrEqual'] = (l$greaterThanOrEqual as String?);
    }
    if (data.containsKey('contains')) {
      final l$contains = data['contains'];
      result$data['contains'] = (l$contains as String?);
    }
    if (data.containsKey('isDistinctFrom')) {
      final l$isDistinctFrom = data['isDistinctFrom'];
      result$data['isDistinctFrom'] = (l$isDistinctFrom as String?);
    }
    if (data.containsKey('isNotDistinctFrom')) {
      final l$isNotDistinctFrom = data['isNotDistinctFrom'];
      result$data['isNotDistinctFrom'] = (l$isNotDistinctFrom as String?);
    }
    if (data.containsKey('stringEndsWith')) {
      final l$stringEndsWith = data['stringEndsWith'];
      result$data['stringEndsWith'] = (l$stringEndsWith as String?);
    }
    if (data.containsKey('stringStartsWith')) {
      final l$stringStartsWith = data['stringStartsWith'];
      result$data['stringStartsWith'] = (l$stringStartsWith as String?);
    }
    if (data.containsKey('like')) {
      final l$like = data['like'];
      result$data['like'] = (l$like as String?);
    }
    if (data.containsKey('ilike')) {
      final l$ilike = data['ilike'];
      result$data['ilike'] = (l$ilike as String?);
    }
    return Input_AttendanceRecordFilterPersonName._(result$data);
  }

  Map<String, dynamic> _$data;

  bool? get isNil => (_$data['isNil'] as bool?);

  String? get eq => (_$data['eq'] as String?);

  String? get notEq => (_$data['notEq'] as String?);

  List<String?>? get $in => (_$data['in'] as List<String?>?);

  String? get lessThan => (_$data['lessThan'] as String?);

  String? get greaterThan => (_$data['greaterThan'] as String?);

  String? get lessThanOrEqual => (_$data['lessThanOrEqual'] as String?);

  String? get greaterThanOrEqual => (_$data['greaterThanOrEqual'] as String?);

  String? get contains => (_$data['contains'] as String?);

  String? get isDistinctFrom => (_$data['isDistinctFrom'] as String?);

  String? get isNotDistinctFrom => (_$data['isNotDistinctFrom'] as String?);

  String? get stringEndsWith => (_$data['stringEndsWith'] as String?);

  String? get stringStartsWith => (_$data['stringStartsWith'] as String?);

  String? get like => (_$data['like'] as String?);

  String? get ilike => (_$data['ilike'] as String?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('isNil')) {
      final l$isNil = isNil;
      result$data['isNil'] = l$isNil;
    }
    if (_$data.containsKey('eq')) {
      final l$eq = eq;
      result$data['eq'] = l$eq;
    }
    if (_$data.containsKey('notEq')) {
      final l$notEq = notEq;
      result$data['notEq'] = l$notEq;
    }
    if (_$data.containsKey('in')) {
      final l$$in = $in;
      result$data['in'] = l$$in?.map((e) => e).toList();
    }
    if (_$data.containsKey('lessThan')) {
      final l$lessThan = lessThan;
      result$data['lessThan'] = l$lessThan;
    }
    if (_$data.containsKey('greaterThan')) {
      final l$greaterThan = greaterThan;
      result$data['greaterThan'] = l$greaterThan;
    }
    if (_$data.containsKey('lessThanOrEqual')) {
      final l$lessThanOrEqual = lessThanOrEqual;
      result$data['lessThanOrEqual'] = l$lessThanOrEqual;
    }
    if (_$data.containsKey('greaterThanOrEqual')) {
      final l$greaterThanOrEqual = greaterThanOrEqual;
      result$data['greaterThanOrEqual'] = l$greaterThanOrEqual;
    }
    if (_$data.containsKey('contains')) {
      final l$contains = contains;
      result$data['contains'] = l$contains;
    }
    if (_$data.containsKey('isDistinctFrom')) {
      final l$isDistinctFrom = isDistinctFrom;
      result$data['isDistinctFrom'] = l$isDistinctFrom;
    }
    if (_$data.containsKey('isNotDistinctFrom')) {
      final l$isNotDistinctFrom = isNotDistinctFrom;
      result$data['isNotDistinctFrom'] = l$isNotDistinctFrom;
    }
    if (_$data.containsKey('stringEndsWith')) {
      final l$stringEndsWith = stringEndsWith;
      result$data['stringEndsWith'] = l$stringEndsWith;
    }
    if (_$data.containsKey('stringStartsWith')) {
      final l$stringStartsWith = stringStartsWith;
      result$data['stringStartsWith'] = l$stringStartsWith;
    }
    if (_$data.containsKey('like')) {
      final l$like = like;
      result$data['like'] = l$like;
    }
    if (_$data.containsKey('ilike')) {
      final l$ilike = ilike;
      result$data['ilike'] = l$ilike;
    }
    return result$data;
  }

  CopyWith_Input_AttendanceRecordFilterPersonName<
    Input_AttendanceRecordFilterPersonName
  >
  get copyWith =>
      CopyWith_Input_AttendanceRecordFilterPersonName(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_AttendanceRecordFilterPersonName ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$isNil = isNil;
    final lOther$isNil = other.isNil;
    if (_$data.containsKey('isNil') != other._$data.containsKey('isNil')) {
      return false;
    }
    if (l$isNil != lOther$isNil) {
      return false;
    }
    final l$eq = eq;
    final lOther$eq = other.eq;
    if (_$data.containsKey('eq') != other._$data.containsKey('eq')) {
      return false;
    }
    if (l$eq != lOther$eq) {
      return false;
    }
    final l$notEq = notEq;
    final lOther$notEq = other.notEq;
    if (_$data.containsKey('notEq') != other._$data.containsKey('notEq')) {
      return false;
    }
    if (l$notEq != lOther$notEq) {
      return false;
    }
    final l$$in = $in;
    final lOther$$in = other.$in;
    if (_$data.containsKey('in') != other._$data.containsKey('in')) {
      return false;
    }
    if (l$$in != null && lOther$$in != null) {
      if (l$$in.length != lOther$$in.length) {
        return false;
      }
      for (int i = 0; i < l$$in.length; i++) {
        final l$$in$entry = l$$in[i];
        final lOther$$in$entry = lOther$$in[i];
        if (l$$in$entry != lOther$$in$entry) {
          return false;
        }
      }
    } else if (l$$in != lOther$$in) {
      return false;
    }
    final l$lessThan = lessThan;
    final lOther$lessThan = other.lessThan;
    if (_$data.containsKey('lessThan') !=
        other._$data.containsKey('lessThan')) {
      return false;
    }
    if (l$lessThan != lOther$lessThan) {
      return false;
    }
    final l$greaterThan = greaterThan;
    final lOther$greaterThan = other.greaterThan;
    if (_$data.containsKey('greaterThan') !=
        other._$data.containsKey('greaterThan')) {
      return false;
    }
    if (l$greaterThan != lOther$greaterThan) {
      return false;
    }
    final l$lessThanOrEqual = lessThanOrEqual;
    final lOther$lessThanOrEqual = other.lessThanOrEqual;
    if (_$data.containsKey('lessThanOrEqual') !=
        other._$data.containsKey('lessThanOrEqual')) {
      return false;
    }
    if (l$lessThanOrEqual != lOther$lessThanOrEqual) {
      return false;
    }
    final l$greaterThanOrEqual = greaterThanOrEqual;
    final lOther$greaterThanOrEqual = other.greaterThanOrEqual;
    if (_$data.containsKey('greaterThanOrEqual') !=
        other._$data.containsKey('greaterThanOrEqual')) {
      return false;
    }
    if (l$greaterThanOrEqual != lOther$greaterThanOrEqual) {
      return false;
    }
    final l$contains = contains;
    final lOther$contains = other.contains;
    if (_$data.containsKey('contains') !=
        other._$data.containsKey('contains')) {
      return false;
    }
    if (l$contains != lOther$contains) {
      return false;
    }
    final l$isDistinctFrom = isDistinctFrom;
    final lOther$isDistinctFrom = other.isDistinctFrom;
    if (_$data.containsKey('isDistinctFrom') !=
        other._$data.containsKey('isDistinctFrom')) {
      return false;
    }
    if (l$isDistinctFrom != lOther$isDistinctFrom) {
      return false;
    }
    final l$isNotDistinctFrom = isNotDistinctFrom;
    final lOther$isNotDistinctFrom = other.isNotDistinctFrom;
    if (_$data.containsKey('isNotDistinctFrom') !=
        other._$data.containsKey('isNotDistinctFrom')) {
      return false;
    }
    if (l$isNotDistinctFrom != lOther$isNotDistinctFrom) {
      return false;
    }
    final l$stringEndsWith = stringEndsWith;
    final lOther$stringEndsWith = other.stringEndsWith;
    if (_$data.containsKey('stringEndsWith') !=
        other._$data.containsKey('stringEndsWith')) {
      return false;
    }
    if (l$stringEndsWith != lOther$stringEndsWith) {
      return false;
    }
    final l$stringStartsWith = stringStartsWith;
    final lOther$stringStartsWith = other.stringStartsWith;
    if (_$data.containsKey('stringStartsWith') !=
        other._$data.containsKey('stringStartsWith')) {
      return false;
    }
    if (l$stringStartsWith != lOther$stringStartsWith) {
      return false;
    }
    final l$like = like;
    final lOther$like = other.like;
    if (_$data.containsKey('like') != other._$data.containsKey('like')) {
      return false;
    }
    if (l$like != lOther$like) {
      return false;
    }
    final l$ilike = ilike;
    final lOther$ilike = other.ilike;
    if (_$data.containsKey('ilike') != other._$data.containsKey('ilike')) {
      return false;
    }
    if (l$ilike != lOther$ilike) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$isNil = isNil;
    final l$eq = eq;
    final l$notEq = notEq;
    final l$$in = $in;
    final l$lessThan = lessThan;
    final l$greaterThan = greaterThan;
    final l$lessThanOrEqual = lessThanOrEqual;
    final l$greaterThanOrEqual = greaterThanOrEqual;
    final l$contains = contains;
    final l$isDistinctFrom = isDistinctFrom;
    final l$isNotDistinctFrom = isNotDistinctFrom;
    final l$stringEndsWith = stringEndsWith;
    final l$stringStartsWith = stringStartsWith;
    final l$like = like;
    final l$ilike = ilike;
    return Object.hashAll([
      _$data.containsKey('isNil') ? l$isNil : const {},
      _$data.containsKey('eq') ? l$eq : const {},
      _$data.containsKey('notEq') ? l$notEq : const {},
      _$data.containsKey('in')
          ? l$$in == null
                ? null
                : Object.hashAll(l$$in.map((v) => v))
          : const {},
      _$data.containsKey('lessThan') ? l$lessThan : const {},
      _$data.containsKey('greaterThan') ? l$greaterThan : const {},
      _$data.containsKey('lessThanOrEqual') ? l$lessThanOrEqual : const {},
      _$data.containsKey('greaterThanOrEqual')
          ? l$greaterThanOrEqual
          : const {},
      _$data.containsKey('contains') ? l$contains : const {},
      _$data.containsKey('isDistinctFrom') ? l$isDistinctFrom : const {},
      _$data.containsKey('isNotDistinctFrom') ? l$isNotDistinctFrom : const {},
      _$data.containsKey('stringEndsWith') ? l$stringEndsWith : const {},
      _$data.containsKey('stringStartsWith') ? l$stringStartsWith : const {},
      _$data.containsKey('like') ? l$like : const {},
      _$data.containsKey('ilike') ? l$ilike : const {},
    ]);
  }
}

abstract class CopyWith_Input_AttendanceRecordFilterPersonName<TRes> {
  factory CopyWith_Input_AttendanceRecordFilterPersonName(
    Input_AttendanceRecordFilterPersonName instance,
    TRes Function(Input_AttendanceRecordFilterPersonName) then,
  ) = _CopyWithImpl_Input_AttendanceRecordFilterPersonName;

  factory CopyWith_Input_AttendanceRecordFilterPersonName.stub(TRes res) =
      _CopyWithStubImpl_Input_AttendanceRecordFilterPersonName;

  TRes call({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String?>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? contains,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
    String? stringEndsWith,
    String? stringStartsWith,
    String? like,
    String? ilike,
  });
}

class _CopyWithImpl_Input_AttendanceRecordFilterPersonName<TRes>
    implements CopyWith_Input_AttendanceRecordFilterPersonName<TRes> {
  _CopyWithImpl_Input_AttendanceRecordFilterPersonName(
    this._instance,
    this._then,
  );

  final Input_AttendanceRecordFilterPersonName _instance;

  final TRes Function(Input_AttendanceRecordFilterPersonName) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? isNil = _undefined,
    Object? eq = _undefined,
    Object? notEq = _undefined,
    Object? $in = _undefined,
    Object? lessThan = _undefined,
    Object? greaterThan = _undefined,
    Object? lessThanOrEqual = _undefined,
    Object? greaterThanOrEqual = _undefined,
    Object? contains = _undefined,
    Object? isDistinctFrom = _undefined,
    Object? isNotDistinctFrom = _undefined,
    Object? stringEndsWith = _undefined,
    Object? stringStartsWith = _undefined,
    Object? like = _undefined,
    Object? ilike = _undefined,
  }) => _then(
    Input_AttendanceRecordFilterPersonName._({
      ..._instance._$data,
      if (isNil != _undefined) 'isNil': (isNil as bool?),
      if (eq != _undefined) 'eq': (eq as String?),
      if (notEq != _undefined) 'notEq': (notEq as String?),
      if ($in != _undefined) 'in': ($in as List<String?>?),
      if (lessThan != _undefined) 'lessThan': (lessThan as String?),
      if (greaterThan != _undefined) 'greaterThan': (greaterThan as String?),
      if (lessThanOrEqual != _undefined)
        'lessThanOrEqual': (lessThanOrEqual as String?),
      if (greaterThanOrEqual != _undefined)
        'greaterThanOrEqual': (greaterThanOrEqual as String?),
      if (contains != _undefined) 'contains': (contains as String?),
      if (isDistinctFrom != _undefined)
        'isDistinctFrom': (isDistinctFrom as String?),
      if (isNotDistinctFrom != _undefined)
        'isNotDistinctFrom': (isNotDistinctFrom as String?),
      if (stringEndsWith != _undefined)
        'stringEndsWith': (stringEndsWith as String?),
      if (stringStartsWith != _undefined)
        'stringStartsWith': (stringStartsWith as String?),
      if (like != _undefined) 'like': (like as String?),
      if (ilike != _undefined) 'ilike': (ilike as String?),
    }),
  );
}

class _CopyWithStubImpl_Input_AttendanceRecordFilterPersonName<TRes>
    implements CopyWith_Input_AttendanceRecordFilterPersonName<TRes> {
  _CopyWithStubImpl_Input_AttendanceRecordFilterPersonName(this._res);

  TRes _res;

  call({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String?>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? contains,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
    String? stringEndsWith,
    String? stringStartsWith,
    String? like,
    String? ilike,
  }) => _res;
}

class Input_AttendanceRecordFilterMeetingName {
  factory Input_AttendanceRecordFilterMeetingName({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String?>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? contains,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
    String? stringEndsWith,
    String? stringStartsWith,
    String? like,
    String? ilike,
  }) => Input_AttendanceRecordFilterMeetingName._({
    if (isNil != null) r'isNil': isNil,
    if (eq != null) r'eq': eq,
    if (notEq != null) r'notEq': notEq,
    if ($in != null) r'in': $in,
    if (lessThan != null) r'lessThan': lessThan,
    if (greaterThan != null) r'greaterThan': greaterThan,
    if (lessThanOrEqual != null) r'lessThanOrEqual': lessThanOrEqual,
    if (greaterThanOrEqual != null) r'greaterThanOrEqual': greaterThanOrEqual,
    if (contains != null) r'contains': contains,
    if (isDistinctFrom != null) r'isDistinctFrom': isDistinctFrom,
    if (isNotDistinctFrom != null) r'isNotDistinctFrom': isNotDistinctFrom,
    if (stringEndsWith != null) r'stringEndsWith': stringEndsWith,
    if (stringStartsWith != null) r'stringStartsWith': stringStartsWith,
    if (like != null) r'like': like,
    if (ilike != null) r'ilike': ilike,
  });

  Input_AttendanceRecordFilterMeetingName._(this._$data);

  factory Input_AttendanceRecordFilterMeetingName.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('isNil')) {
      final l$isNil = data['isNil'];
      result$data['isNil'] = (l$isNil as bool?);
    }
    if (data.containsKey('eq')) {
      final l$eq = data['eq'];
      result$data['eq'] = (l$eq as String?);
    }
    if (data.containsKey('notEq')) {
      final l$notEq = data['notEq'];
      result$data['notEq'] = (l$notEq as String?);
    }
    if (data.containsKey('in')) {
      final l$$in = data['in'];
      result$data['in'] = (l$$in as List<dynamic>?)
          ?.map((e) => (e as String?))
          .toList();
    }
    if (data.containsKey('lessThan')) {
      final l$lessThan = data['lessThan'];
      result$data['lessThan'] = (l$lessThan as String?);
    }
    if (data.containsKey('greaterThan')) {
      final l$greaterThan = data['greaterThan'];
      result$data['greaterThan'] = (l$greaterThan as String?);
    }
    if (data.containsKey('lessThanOrEqual')) {
      final l$lessThanOrEqual = data['lessThanOrEqual'];
      result$data['lessThanOrEqual'] = (l$lessThanOrEqual as String?);
    }
    if (data.containsKey('greaterThanOrEqual')) {
      final l$greaterThanOrEqual = data['greaterThanOrEqual'];
      result$data['greaterThanOrEqual'] = (l$greaterThanOrEqual as String?);
    }
    if (data.containsKey('contains')) {
      final l$contains = data['contains'];
      result$data['contains'] = (l$contains as String?);
    }
    if (data.containsKey('isDistinctFrom')) {
      final l$isDistinctFrom = data['isDistinctFrom'];
      result$data['isDistinctFrom'] = (l$isDistinctFrom as String?);
    }
    if (data.containsKey('isNotDistinctFrom')) {
      final l$isNotDistinctFrom = data['isNotDistinctFrom'];
      result$data['isNotDistinctFrom'] = (l$isNotDistinctFrom as String?);
    }
    if (data.containsKey('stringEndsWith')) {
      final l$stringEndsWith = data['stringEndsWith'];
      result$data['stringEndsWith'] = (l$stringEndsWith as String?);
    }
    if (data.containsKey('stringStartsWith')) {
      final l$stringStartsWith = data['stringStartsWith'];
      result$data['stringStartsWith'] = (l$stringStartsWith as String?);
    }
    if (data.containsKey('like')) {
      final l$like = data['like'];
      result$data['like'] = (l$like as String?);
    }
    if (data.containsKey('ilike')) {
      final l$ilike = data['ilike'];
      result$data['ilike'] = (l$ilike as String?);
    }
    return Input_AttendanceRecordFilterMeetingName._(result$data);
  }

  Map<String, dynamic> _$data;

  bool? get isNil => (_$data['isNil'] as bool?);

  String? get eq => (_$data['eq'] as String?);

  String? get notEq => (_$data['notEq'] as String?);

  List<String?>? get $in => (_$data['in'] as List<String?>?);

  String? get lessThan => (_$data['lessThan'] as String?);

  String? get greaterThan => (_$data['greaterThan'] as String?);

  String? get lessThanOrEqual => (_$data['lessThanOrEqual'] as String?);

  String? get greaterThanOrEqual => (_$data['greaterThanOrEqual'] as String?);

  String? get contains => (_$data['contains'] as String?);

  String? get isDistinctFrom => (_$data['isDistinctFrom'] as String?);

  String? get isNotDistinctFrom => (_$data['isNotDistinctFrom'] as String?);

  String? get stringEndsWith => (_$data['stringEndsWith'] as String?);

  String? get stringStartsWith => (_$data['stringStartsWith'] as String?);

  String? get like => (_$data['like'] as String?);

  String? get ilike => (_$data['ilike'] as String?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('isNil')) {
      final l$isNil = isNil;
      result$data['isNil'] = l$isNil;
    }
    if (_$data.containsKey('eq')) {
      final l$eq = eq;
      result$data['eq'] = l$eq;
    }
    if (_$data.containsKey('notEq')) {
      final l$notEq = notEq;
      result$data['notEq'] = l$notEq;
    }
    if (_$data.containsKey('in')) {
      final l$$in = $in;
      result$data['in'] = l$$in?.map((e) => e).toList();
    }
    if (_$data.containsKey('lessThan')) {
      final l$lessThan = lessThan;
      result$data['lessThan'] = l$lessThan;
    }
    if (_$data.containsKey('greaterThan')) {
      final l$greaterThan = greaterThan;
      result$data['greaterThan'] = l$greaterThan;
    }
    if (_$data.containsKey('lessThanOrEqual')) {
      final l$lessThanOrEqual = lessThanOrEqual;
      result$data['lessThanOrEqual'] = l$lessThanOrEqual;
    }
    if (_$data.containsKey('greaterThanOrEqual')) {
      final l$greaterThanOrEqual = greaterThanOrEqual;
      result$data['greaterThanOrEqual'] = l$greaterThanOrEqual;
    }
    if (_$data.containsKey('contains')) {
      final l$contains = contains;
      result$data['contains'] = l$contains;
    }
    if (_$data.containsKey('isDistinctFrom')) {
      final l$isDistinctFrom = isDistinctFrom;
      result$data['isDistinctFrom'] = l$isDistinctFrom;
    }
    if (_$data.containsKey('isNotDistinctFrom')) {
      final l$isNotDistinctFrom = isNotDistinctFrom;
      result$data['isNotDistinctFrom'] = l$isNotDistinctFrom;
    }
    if (_$data.containsKey('stringEndsWith')) {
      final l$stringEndsWith = stringEndsWith;
      result$data['stringEndsWith'] = l$stringEndsWith;
    }
    if (_$data.containsKey('stringStartsWith')) {
      final l$stringStartsWith = stringStartsWith;
      result$data['stringStartsWith'] = l$stringStartsWith;
    }
    if (_$data.containsKey('like')) {
      final l$like = like;
      result$data['like'] = l$like;
    }
    if (_$data.containsKey('ilike')) {
      final l$ilike = ilike;
      result$data['ilike'] = l$ilike;
    }
    return result$data;
  }

  CopyWith_Input_AttendanceRecordFilterMeetingName<
    Input_AttendanceRecordFilterMeetingName
  >
  get copyWith =>
      CopyWith_Input_AttendanceRecordFilterMeetingName(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_AttendanceRecordFilterMeetingName ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$isNil = isNil;
    final lOther$isNil = other.isNil;
    if (_$data.containsKey('isNil') != other._$data.containsKey('isNil')) {
      return false;
    }
    if (l$isNil != lOther$isNil) {
      return false;
    }
    final l$eq = eq;
    final lOther$eq = other.eq;
    if (_$data.containsKey('eq') != other._$data.containsKey('eq')) {
      return false;
    }
    if (l$eq != lOther$eq) {
      return false;
    }
    final l$notEq = notEq;
    final lOther$notEq = other.notEq;
    if (_$data.containsKey('notEq') != other._$data.containsKey('notEq')) {
      return false;
    }
    if (l$notEq != lOther$notEq) {
      return false;
    }
    final l$$in = $in;
    final lOther$$in = other.$in;
    if (_$data.containsKey('in') != other._$data.containsKey('in')) {
      return false;
    }
    if (l$$in != null && lOther$$in != null) {
      if (l$$in.length != lOther$$in.length) {
        return false;
      }
      for (int i = 0; i < l$$in.length; i++) {
        final l$$in$entry = l$$in[i];
        final lOther$$in$entry = lOther$$in[i];
        if (l$$in$entry != lOther$$in$entry) {
          return false;
        }
      }
    } else if (l$$in != lOther$$in) {
      return false;
    }
    final l$lessThan = lessThan;
    final lOther$lessThan = other.lessThan;
    if (_$data.containsKey('lessThan') !=
        other._$data.containsKey('lessThan')) {
      return false;
    }
    if (l$lessThan != lOther$lessThan) {
      return false;
    }
    final l$greaterThan = greaterThan;
    final lOther$greaterThan = other.greaterThan;
    if (_$data.containsKey('greaterThan') !=
        other._$data.containsKey('greaterThan')) {
      return false;
    }
    if (l$greaterThan != lOther$greaterThan) {
      return false;
    }
    final l$lessThanOrEqual = lessThanOrEqual;
    final lOther$lessThanOrEqual = other.lessThanOrEqual;
    if (_$data.containsKey('lessThanOrEqual') !=
        other._$data.containsKey('lessThanOrEqual')) {
      return false;
    }
    if (l$lessThanOrEqual != lOther$lessThanOrEqual) {
      return false;
    }
    final l$greaterThanOrEqual = greaterThanOrEqual;
    final lOther$greaterThanOrEqual = other.greaterThanOrEqual;
    if (_$data.containsKey('greaterThanOrEqual') !=
        other._$data.containsKey('greaterThanOrEqual')) {
      return false;
    }
    if (l$greaterThanOrEqual != lOther$greaterThanOrEqual) {
      return false;
    }
    final l$contains = contains;
    final lOther$contains = other.contains;
    if (_$data.containsKey('contains') !=
        other._$data.containsKey('contains')) {
      return false;
    }
    if (l$contains != lOther$contains) {
      return false;
    }
    final l$isDistinctFrom = isDistinctFrom;
    final lOther$isDistinctFrom = other.isDistinctFrom;
    if (_$data.containsKey('isDistinctFrom') !=
        other._$data.containsKey('isDistinctFrom')) {
      return false;
    }
    if (l$isDistinctFrom != lOther$isDistinctFrom) {
      return false;
    }
    final l$isNotDistinctFrom = isNotDistinctFrom;
    final lOther$isNotDistinctFrom = other.isNotDistinctFrom;
    if (_$data.containsKey('isNotDistinctFrom') !=
        other._$data.containsKey('isNotDistinctFrom')) {
      return false;
    }
    if (l$isNotDistinctFrom != lOther$isNotDistinctFrom) {
      return false;
    }
    final l$stringEndsWith = stringEndsWith;
    final lOther$stringEndsWith = other.stringEndsWith;
    if (_$data.containsKey('stringEndsWith') !=
        other._$data.containsKey('stringEndsWith')) {
      return false;
    }
    if (l$stringEndsWith != lOther$stringEndsWith) {
      return false;
    }
    final l$stringStartsWith = stringStartsWith;
    final lOther$stringStartsWith = other.stringStartsWith;
    if (_$data.containsKey('stringStartsWith') !=
        other._$data.containsKey('stringStartsWith')) {
      return false;
    }
    if (l$stringStartsWith != lOther$stringStartsWith) {
      return false;
    }
    final l$like = like;
    final lOther$like = other.like;
    if (_$data.containsKey('like') != other._$data.containsKey('like')) {
      return false;
    }
    if (l$like != lOther$like) {
      return false;
    }
    final l$ilike = ilike;
    final lOther$ilike = other.ilike;
    if (_$data.containsKey('ilike') != other._$data.containsKey('ilike')) {
      return false;
    }
    if (l$ilike != lOther$ilike) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$isNil = isNil;
    final l$eq = eq;
    final l$notEq = notEq;
    final l$$in = $in;
    final l$lessThan = lessThan;
    final l$greaterThan = greaterThan;
    final l$lessThanOrEqual = lessThanOrEqual;
    final l$greaterThanOrEqual = greaterThanOrEqual;
    final l$contains = contains;
    final l$isDistinctFrom = isDistinctFrom;
    final l$isNotDistinctFrom = isNotDistinctFrom;
    final l$stringEndsWith = stringEndsWith;
    final l$stringStartsWith = stringStartsWith;
    final l$like = like;
    final l$ilike = ilike;
    return Object.hashAll([
      _$data.containsKey('isNil') ? l$isNil : const {},
      _$data.containsKey('eq') ? l$eq : const {},
      _$data.containsKey('notEq') ? l$notEq : const {},
      _$data.containsKey('in')
          ? l$$in == null
                ? null
                : Object.hashAll(l$$in.map((v) => v))
          : const {},
      _$data.containsKey('lessThan') ? l$lessThan : const {},
      _$data.containsKey('greaterThan') ? l$greaterThan : const {},
      _$data.containsKey('lessThanOrEqual') ? l$lessThanOrEqual : const {},
      _$data.containsKey('greaterThanOrEqual')
          ? l$greaterThanOrEqual
          : const {},
      _$data.containsKey('contains') ? l$contains : const {},
      _$data.containsKey('isDistinctFrom') ? l$isDistinctFrom : const {},
      _$data.containsKey('isNotDistinctFrom') ? l$isNotDistinctFrom : const {},
      _$data.containsKey('stringEndsWith') ? l$stringEndsWith : const {},
      _$data.containsKey('stringStartsWith') ? l$stringStartsWith : const {},
      _$data.containsKey('like') ? l$like : const {},
      _$data.containsKey('ilike') ? l$ilike : const {},
    ]);
  }
}
