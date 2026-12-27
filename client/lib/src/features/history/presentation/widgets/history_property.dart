import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/date_time_extensions.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/image_object_widget.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_list.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/history/domain/models/history_tracking.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class HistoryProperty<T extends LastRecordedByInfo> extends StatelessWidget {
  static DateFormat _dateFormat(
    Translations texts, {
    required bool showTime,
  }) {
    final patterns = texts.history.historyProperty;

    return DateFormat(
      [patterns.datePattern, if (showTime) patterns.timePattern].join('\n'),
      'ar-EG',
    );
  }

  /// Opens the paginated "recorded by" history list produced by
  /// [getHistoryListController] in a dialog and disposes the controller after.
  /// Shared with the attendance KPI cards, which reuse this list without the
  /// surrounding [HistoryProperty] tile.
  static Future<void> showHistoryDialog<T extends LastRecordedByInfo>(
    BuildContext context,
    ViewableObjectListController<T> Function() getHistoryListController, {
    bool showTime = true,
  }) async {
    final viewableObjectListController = getHistoryListController();
    final dateFormat = _dateFormat(
      Translations.of(context),
      showTime: showTime,
    );

    await showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          child: ViewableObjectList<T>(
            objectsController: viewableObjectListController,
            itemBuilder:
                (
                  _,
                  o,
                  config,
                ) => ViewableObjectWidget<User>(
                  o.user ??
                      User(
                        name: o.name,
                        uid: o.recordedBy ?? '',
                      ),
                  photo: ImageObjectWidget(
                    o.user ??
                        User(
                          name: o.name,
                          uid: o.recordedBy ?? '',
                        ),
                  ),
                  subtitle: Text(
                    dateFormat.format(o.time),
                    key: HistoryPropertyKeys.recordedAtFor(o.id),
                  ),
                  onLongPress: switch (config?.onLongPress) {
                    final onLongPress? => (_) => onLongPress(o),
                    null => null,
                  },
                  onTap: switch (config?.onTap) {
                    final onTap? => (_) => onTap(o),
                    null => null,
                  },
                  trailing: config?.trailing,
                ),
          ),
        );
      },
    );
    await viewableObjectListController.dispose();
  }

  final String name;
  final bool showTime;
  final DateTime? value;
  final ViewableObjectListController<T> Function() getHistoryListController;
  final HistoryTracking trackedAs;

  void _openHistory(BuildContext context) {
    _maybeTrack(HistoryDialogOpen.new);
    unawaited(
      showHistoryDialog<T>(
        context,
        getHistoryListController,
        showTime: showTime,
      ),
    );
  }

  final void Function()? onRecordNow;

  const HistoryProperty({
    required this.name,
    required this.getHistoryListController,
    this.showTime = true,
    this.trackedAs = const UntrackedHistory(),
    this.onRecordNow,
    this.value,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final value = this.value;

    return ListTile(
      title: Text(
        name,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      subtitle: InkWell(
        onTap: () => _openHistory(context),
        child: Row(
          spacing: 10,
          children: [
            Expanded(
              child: Text(
                value?.toDurationString() ?? '',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Text(
              value != null
                  ? _dateFormat(
                      Translations.of(context),
                      showTime: showTime,
                    ).format(value)
                  : '',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            if (onRecordNow != null)
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                onPressed: () {
                  _maybeTrack(HistoryRecordNowTap.new);
                  onRecordNow?.call();
                },
                icon: const Icon(Symbols.task_alt),
                label: Text(
                  Translations.of(context).history.historyProperty.recordNow,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _maybeTrack(AnalyticsEvent Function(TrackedHistory) eventOf) {
    final tracking = trackedAs;
    if (tracking is! TrackedHistory) return;

    AnalyticsService.I.track(eventOf(tracking));
  }
}

abstract final class HistoryPropertyKeys extends WidgetKeys {
  static Key recordedAtFor(String recordId) =>
      ValueKey((HistoryPropertyKeys, #recordedAtFor, recordId));
}
