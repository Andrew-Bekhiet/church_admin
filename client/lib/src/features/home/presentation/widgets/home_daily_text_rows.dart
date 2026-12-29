import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/home/domain/models/home_daily_data.dart';
import 'package:church_admin/src/features/home/domain/models/home_daily_data_type.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_section_header.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «اليوم»: a row for each of today's texts, each with a line of it.
class HomeDailyTextRows extends StatelessWidget {
  /// Today's texts; null while they load.
  final HomeDailyData? dailyData;
  final ValueChanged<HomeDailyDataType> onTap;

  const HomeDailyTextRows({
    required this.dailyData,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);

    return Column(
      key: HomeDailyTextRowsKeys.self,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSectionHeader(
          key: HomeDailyTextRowsKeys.header,
          title: Translations.of(context).home.dailyRows.header,
        ),
        if (dailyData case final dailyData?)
          Card.outlined(
            color: colorScheme.surfaceContainerLow,
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final type in HomeDailyDataType.values)
                  SessionReplayUnmask(
                    child: InkWell(
                      key: HomeDailyTextRowsKeys.rowFor(type),
                      onTap: () => onTap(type),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 54),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          child: Row(
                            spacing: 12,
                            children: [
                              Icon(type.icon, color: colorScheme.primary),
                              Text(
                                type.title,
                                key: HomeDailyTextRowsKeys.titleFor(type),
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  dailyData.previewOf(type),
                                  key: HomeDailyTextRowsKeys.previewFor(type),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              Icon(
                                Symbols.chevron_forward,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          )
        else
          const Padding(
            padding: EdgeInsetsDirectional.all(16),
            child: Center(
              child: CircularProgressIndicator(
                key: HomeDailyTextRowsKeys.loading,
              ),
            ),
          ),
      ],
    );
  }
}

abstract final class HomeDailyTextRowsKeys extends WidgetKeys {
  static const Key self = ValueKey((HomeDailyTextRowsKeys, #self));
  static const Key header = ValueKey((HomeDailyTextRowsKeys, #header));
  static const Key loading = ValueKey((HomeDailyTextRowsKeys, #loading));

  static Key rowFor(HomeDailyDataType type) =>
      ValueKey((HomeDailyTextRowsKeys, #rowFor, type));

  static Key titleFor(HomeDailyDataType type) =>
      ValueKey((HomeDailyTextRowsKeys, #titleFor, type));

  static Key previewFor(HomeDailyDataType type) =>
      ValueKey((HomeDailyTextRowsKeys, #previewFor, type));
}
