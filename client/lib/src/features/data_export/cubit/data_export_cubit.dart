import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/services/functions_service.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/dot_field.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/gender_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/logical_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/class.dart';
import 'package:church_admin/src/features/data_entry/domain/models/gender.dart';
import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/study_year.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:church_admin/src/features/data_entry/presentation/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/data_export/application/export_operations_storage.dart';
import 'package:church_admin/src/features/data_export/cubit/data_export_state.dart';
import 'package:church_admin/src/features/data_export/domain/models/data_export_file.dart';
import 'package:church_admin/src/features/data_export/domain/models/export_file_open_source.dart';
import 'package:church_admin/src/features/home/application/home_search_cubit.dart';
import 'package:church_admin/src/features/user_management/data/models/user_admin_scope.dart';
import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_file/open_file.dart';
import 'package:rxdart/rxdart.dart';

class DataExportCubit extends Cubit<DataExportState> {
  late final BehaviorSubject<String?> searchController = BehaviorSubject.seeded(
    null,
  );

  ViewableObjectListController<Area>? _areasController;
  ViewableObjectListController<Service>? _servicesController;
  ViewableObjectListController<Class>? _classesController;
  ViewableObjectListController<Group>? _groupsController;

  late final StreamSubscription<String> _selectionSearchSubscription;

  final FunctionsService _functionsService;
  final AuthBloc _authBloc;
  final ExportOperationsStorage _exportOperationsStorage;
  final DatabaseService _databaseService;
  final AnalyticsService _analyticsService;

  bool get _canExportAllData =>
      _authBloc.currentUserData?.permissions.exportAllData ?? false;

  DataExportCubit({
    FunctionsService? functionsService,
    AuthBloc? authBloc,
    ExportOperationsStorage? exportOperationsStorage,
    DatabaseService? databaseService,
    AnalyticsService? analyticsService,
  }) : _functionsService = functionsService ?? FunctionsService.I,
       _authBloc = authBloc ?? AuthBloc.I,
       _exportOperationsStorage =
           exportOperationsStorage ?? ExportOperationsStorage.I,
       _databaseService = databaseService ?? DatabaseService.I,
       _analyticsService = analyticsService ?? AnalyticsService.I,
       super(const DataExportLoading()) {
    _selectionSearchSubscription = searchController
        .debounceTime(HomeSearchCubit.debounceDuration)
        .whereNotNull()
        .distinct()
        .where((query) => query.isNotEmpty)
        .listen(
          (query) => _analyticsService.track(
            ExportSelectionSearchRun(queryLength: query.length),
          ),
        );
    unawaited(_showSavedFilesOrStartNewExport());
  }

  Future<void> _showSavedFilesOrStartNewExport() async {
    final files = await _exportOperationsStorage.listSavedFiles();

    if (files.isNotEmpty) {
      emit(DataExportListSavedFiles(files: _sortFilesByLastModified(files)));
    } else {
      _showSelection();
    }
  }

  List<DataExportFile> _sortFilesByLastModified(List<DataExportFile> files) =>
      files.sortedBy((file) => file.lastModified);

  Future<void> switchToSavedFiles() async {
    final files = await _exportOperationsStorage.listSavedFiles();

    emit(DataExportListSavedFiles(files: _sortFilesByLastModified(files)));
  }

  void startNewExport() {
    _analyticsService.track(const ExportNewExportTap());
    _showSelection();
  }

  void _showSelection() {
    emit(_selectionWithSharedControllers());
  }

  DataExportSelectingObjects _selectionWithSharedControllers() {
    final userAdminOnStream = _canExportAllData
        ? null
        : _authBloc.userDataStream.map(
            (u) =>
                u?.adminOn?.map(UserAdminScope.fromAdminOnData).toList() ?? [],
          );

    final areasController = _areasController ??= ViewableObjectListController(
      filterStream: searchController.stream,
      objectsPaginatableStream: _databaseService.areas.streamAll(
        searchQuery: searchController.stream,
        where: userAdminOnStream?.map(
          (adminOn) => [
            Filter(
              AreaFields().id,
              MultiSelectOperator.anyOf,
              _selectExportableIds<Area>(adminOn),
            ),
          ],
        ),
      ),
    );

    final servicesController = _servicesController ??=
        ViewableObjectListController(
          filterStream: searchController.stream,
          objectsPaginatableStream: _databaseService.services.streamAll(
            searchQuery: searchController.stream,
            where: userAdminOnStream?.map(
              (adminOn) => [
                Filter(
                  ServiceFields().id,
                  MultiSelectOperator.anyOf,
                  _selectExportableIds<Service>(adminOn),
                ),
              ],
            ),
          ),
        );

    final classesController = _classesController ??=
        ViewableObjectListController(
          filterStream: searchController.stream,
          objectsPaginatableStream: _databaseService.classes.streamAll(
            searchQuery: searchController.stream,
            where: userAdminOnStream?.map(_exportableClassesFilters),
          ),
        );

    final groupsController = _groupsController ??= ViewableObjectListController(
      filterStream: searchController.stream,
      objectsPaginatableStream: _databaseService.groups.streamAll(
        searchQuery: searchController.stream,
        where: userAdminOnStream?.map(
          (adminOn) => [
            Filter(
              GroupFields().id,
              MultiSelectOperator.anyOf,
              _selectExportableIds<Group>(adminOn),
            ),
          ],
        ),
      ),
    );

    return DataExportSelectingObjects(
      areasController: areasController,
      servicesController: servicesController,
      classesController: classesController,
      groupsController: groupsController,
    );
  }

  List<String> _selectExportableIds<T extends ViewableWithID>(
    List<UserAdminScope<ViewableWithID>> adminOn,
  ) {
    return adminOn
        .whereType<UserAdminScope<T>>()
        .where((adminOn) => adminOn.canExportData)
        .map((adminOn) => adminOn.object.id)
        .toList();
  }

  List<Filter> _exportableClassesFilters(
    List<UserAdminScope<ViewableWithID>> adminOn,
  ) {
    final exportableServiceScopes = adminOn
        .whereType<UserAdminScope<Service>>()
        .where((scope) => scope.canExportData)
        .toList();

    if (exportableServiceScopes.isEmpty) {
      return [
        Filter(ClassFields().id, MultiSelectOperator.anyOf, const <String>[]),
      ];
    }

    return [
      Filter(
        const DotField(),
        LogicalOperator.or,
        exportableServiceScopes
            .map(
              (scope) => Filter(const DotField(), LogicalOperator.and, [
                Filter(
                  ClassFields().service.redirectTo(ServiceFields().id),
                  PrimitiveOperator.eq,
                  scope.object.id,
                ),
                if (scope.gender != Gender.any)
                  Filter(
                    ClassFields().serviceGender,
                    GenderOperator.is$,
                    scope.gender,
                  ),
                if (scope.studyYear case final studyYear?)
                  Filter(
                    ClassFields().studyYear.redirectTo(StudyYearFields().order),
                    PrimitiveOperator.eq,
                    studyYear.order,
                  ),
              ]),
            )
            .toList(),
      ),
    ];
  }

  Future<void> startExport({
    List<String> areasIds = const [],
    List<String> servicesIds = const [],
    List<String> classesIds = const [],
    List<String> groupsIds = const [],
  }) async {
    if (state is! DataExportSelectingObjects) return;

    if (areasIds.isEmpty &&
        servicesIds.isEmpty &&
        classesIds.isEmpty &&
        groupsIds.isEmpty) {
      _analyticsService.track(const ExportEmptySelectionShow());
      _emitListenerState(
        const DataExportMessage('اختر عنصرًا واحدًا على الأقل للمتابعة'),
      );

      return;
    }

    _analyticsService.track(
      ExportStart(
        areaCount: areasIds.length,
        serviceCount: servicesIds.length,
        classCount: classesIds.length,
        groupCount: groupsIds.length,
      ),
    );
    final startedAt = clock.now();
    emit(const DataExportInProgress());
    try {
      final downloadUrl = await _functionsService.exportData(
        areasIds: areasIds,
        servicesIds: servicesIds,
        classesIds: classesIds,
        groupsIds: groupsIds,
      );
      final file = await _exportOperationsStorage.saveFile(
        downloadUrl: downloadUrl,
        onProgress: (progress) =>
            emit(DataExportInProgress(progress: progress)),
      );

      _trackExportFinish(startedAt, isSuccess: true);
      emit(DataExportCompleted(file: file));
    } catch (e, s) {
      _trackExportFinish(startedAt, isSuccess: false);
      unawaited(LoggingService.I.exception(LogRecord(error: e, stackTrace: s)));
      _emitListenerState(DataExportException(e));
      _showSelection();
    }
  }

  void _trackExportFinish(DateTime startedAt, {required bool isSuccess}) =>
      _analyticsService.track(
        ExportFinish(
          duration: clock.now().difference(startedAt),
          isSuccess: isSuccess,
        ),
      );

  void openExportedFile(DataExportFile file, ExportFileOpenSource source) {
    _analyticsService.track(ExportFileOpen(source));
    unawaited(OpenFile.open(file.path));
  }

  void _emitListenerState(DataExportStateListener listenerState) {
    final state = this.state;
    emit(listenerState);
    emit(state);
  }

  @override
  Future<void> close() async {
    await Future.wait(
      [
        _areasController?.dispose(),
        _servicesController?.dispose(),
        _classesController?.dispose(),
        _groupsController?.dispose(),
        _selectionSearchSubscription.cancel(),
        searchController.close(),
      ].nonNulls,
    );

    await super.close();
  }
}
