import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/domain/entity/id.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/widgets/ca_error_dialog.dart';
import 'package:church_admin/src/core/widgets/title_search_field.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/data_export/application/data_export_cubit.dart';
import 'package:church_admin/src/features/data_export/application/data_export_state.dart';
import 'package:church_admin/src/features/data_export/application/export_operations_storage.dart';
import 'package:church_admin/src/features/data_export/domain/models/export_file_open_source.dart';
import 'package:church_admin/src/features/data_export/presentation/widgets/export_completed_body.dart';
import 'package:church_admin/src/features/data_export/presentation/widgets/export_in_progress_body.dart';
import 'package:church_admin/src/features/data_export/presentation/widgets/export_list_saved_files_body.dart';
import 'package:church_admin/src/features/data_export/presentation/widgets/export_loaded_body.dart';
import 'package:church_admin/src/features/entity_kit/application/list_selection/list_selection_cubit.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class ExportEntitiesSelectionScreen extends ConsumerStatefulWidget {
  const ExportEntitiesSelectionScreen({super.key});

  @override
  ConsumerState<ExportEntitiesSelectionScreen> createState() =>
      _ExportEntitiesSelectionScreenState();
}

class _ExportEntitiesSelectionScreenState
    extends ConsumerState<ExportEntitiesSelectionScreen> {
  late final DataExportCubit _cubit = DataExportCubit(
    functionsService: ref.read(functionsServiceProvider),
    authBloc: ref.read(authBlocProvider),
    exportOperationsStorage: ref.read(ExportOperationsStorage.provider),
    databaseService: ref.read(databaseServiceProvider),
    analyticsService: AnalyticsService.I,
    loggingService: LoggingService.I,
  );
  final ListSelectionCubit _areasSelection = ListSelectionCubit.alwaysActive();
  final ListSelectionCubit _servicesSelection =
      ListSelectionCubit.alwaysActive();
  final ListSelectionCubit _classesSelection =
      ListSelectionCubit.alwaysActive();
  final ListSelectionCubit _groupsSelection = ListSelectionCubit.alwaysActive();

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).dataExport;

    return BlocConsumer<DataExportCubit, DataExportState>(
      bloc: _cubit,
      listenWhen: (_, current) => current is DataExportStateListener,
      listener: (context, state) => switch (state) {
        DataExportStateBuilder() => null,
        DataExportMessage(:final message) =>
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          ),
        DataExportException(:final error) => showDialog<void>(
          context: context,
          builder: (_) => CAErrorDialog(exception: error),
        ),
      },
      buildWhen: (_, current) => current is DataExportStateBuilder,
      builder: (context, state) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;

        return DefaultTabController(
          length: 4,
          child: Scaffold(
            appBar: switch (state) {
              DataExportListSavedFiles() => AppBar(
                centerTitle: false,
                toolbarHeight: 84,
                titleSpacing: 0,
                title: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 4,
                    children: [
                      Text(
                        texts.savedFiles.title,
                        style: theme.textTheme.titleLarge,
                      ),
                      Text(
                        texts.savedFiles.hint,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                scrolledUnderElevation: 2,
              ),
              DataExportSelectingObjects() => AppBar(
                title: TitleSearchField(
                  searchStream: _cubit.searchController,
                  title: Text(texts.selection.title),
                ),
                bottom: TabBar(
                  tabs: [
                    Tab(
                      icon: Icon(
                        ref
                            .read(viewableObjectServiceProvider)
                            .getDefaultIconFor<Area>(),
                      ),
                      child: Text(
                        texts.selection.areasTab,
                        key: ExportEntitiesSelectionScreenKeys.areasTab,
                      ),
                    ),
                    Tab(
                      icon: Icon(
                        ref
                            .read(viewableObjectServiceProvider)
                            .getDefaultIconFor<Service>(),
                      ),
                      child: Text(
                        texts.selection.servicesTab,
                        key: ExportEntitiesSelectionScreenKeys.servicesTab,
                      ),
                    ),
                    Tab(
                      icon: Icon(
                        ref
                            .read(viewableObjectServiceProvider)
                            .getDefaultIconFor<Class>(),
                      ),
                      text: texts.selection.classesTab,
                    ),
                    Tab(
                      icon: Icon(
                        ref
                            .read(viewableObjectServiceProvider)
                            .getDefaultIconFor<Group>(),
                      ),
                      text: texts.selection.groupsTab,
                    ),
                  ],
                ),
              ),
              _ => null,
            },
            body: switch (state) {
              DataExportStateListener() => null,
              DataExportLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              DataExportListSavedFiles(:final files) =>
                ExportListSavedFilesBody(
                  files: files,
                  onTap: (file) => _cubit.openExportedFile(
                    file,
                    ExportFileOpenSource.savedList,
                  ),
                  onNewExport: _cubit.startNewExport,
                ),
              DataExportSelectingObjects(
                :final areasController,
                :final servicesController,
                :final classesController,
                :final groupsController,
              ) =>
                ExportLoadedBody(
                  areasController: areasController,
                  servicesController: servicesController,
                  classesController: classesController,
                  groupsController: groupsController,
                  areasSelection: _areasSelection,
                  servicesSelection: _servicesSelection,
                  classesSelection: _classesSelection,
                  groupsSelection: _groupsSelection,
                ),
              DataExportInProgress(:final progress) => ExportInProgressBody(
                progress: progress,
              ),
              DataExportCompleted(:final file) => ExportCompletedBody(
                onDownload: () => _cubit.openExportedFile(
                  file,
                  ExportFileOpenSource.completedScreen,
                ),
                onDismiss: _cubit.switchToSavedFiles,
              ),
            },
            floatingActionButton: switch (state) {
              DataExportListSavedFiles() => FloatingActionButton.extended(
                onPressed: _cubit.startNewExport,
                icon: const Icon(Symbols.upload),
                label: Text(texts.savedFiles.startNewExportButton),
              ),
              DataExportSelectingObjects() => FloatingActionButton.extended(
                key: ExportEntitiesSelectionScreenKeys.startExportButton,
                onPressed: () => _cubit.startExport(
                  areasIds: _selectedIdsIn(_areasSelection),
                  servicesIds: _selectedIdsIn(_servicesSelection),
                  classesIds: _selectedIdsIn(_classesSelection),
                  groupsIds: _selectedIdsIn(_groupsSelection),
                ),
                icon: const Icon(Symbols.play_arrow),
                label: Text(texts.selection.startExportButton),
              ),
              _ => null,
            },
          ),
        );
      },
    );
  }

  List<String> _selectedIdsIn(ListSelectionCubit selection) =>
      selection.state.selectedOfType<ID>().map((e) => e.id).toList();

  @override
  void dispose() {
    unawaited(_cubit.close());
    for (final selection in [
      _areasSelection,
      _servicesSelection,
      _classesSelection,
      _groupsSelection,
    ]) {
      unawaited(selection.close());
    }
    super.dispose();
  }
}

abstract final class ExportEntitiesSelectionScreenKeys extends WidgetKeys {
  static const Key areasTab = ValueKey((
    ExportEntitiesSelectionScreenKeys,
    #areasTab,
  ));
  static const Key servicesTab = ValueKey((
    ExportEntitiesSelectionScreenKeys,
    #servicesTab,
  ));
  static const Key startExportButton = ValueKey((
    ExportEntitiesSelectionScreenKeys,
    #startExportButton,
  ));
}
