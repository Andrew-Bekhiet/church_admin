import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/home/application/home_cubit.dart';
import 'package:church_admin/src/features/home/application/home_state.dart';
import 'package:church_admin/src/features/home/domain/models/home_daily_data_type.dart';
import 'package:church_admin/src/features/home/domain/models/home_daily_sneksar.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_daily_sneksar_body.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class HomeDailyTextSheet extends ConsumerWidget {
  static const double _maxHeightFraction = 0.7;

  static Future<void> show(BuildContext context, HomeDailyDataType type) {
    final homeCubit = context.read<HomeCubit>();

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * _maxHeightFraction,
      ),
      builder: (_) => BlocProvider.value(
        value: homeCubit,
        child: HomeDailyTextSheet(type: type),
      ),
    );
  }

  final HomeDailyDataType type;

  const HomeDailyTextSheet({required this.type, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).home;
    final textTheme = TextTheme.of(context);
    final homeCubit = context.read<HomeCubit>();

    return BlocSelector<HomeCubit, HomeState, String?>(
      selector: (state) => state.dailyData?.select(type),
      builder: (_, text) {
        if (text == null) return const SizedBox.shrink();

        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [
                  Icon(type.icon),
                  Text(
                    type.title,
                    key: HomeDailyTextSheetKeys.title,
                    style: textTheme.titleLarge,
                  ),
                ],
              ),
              switch (type) {
                HomeDailyDataType.sneksar => HomeDailySneksarBody(
                  sneksar: HomeDailySneksar.parse(text),
                ),
                HomeDailyDataType.verse || HomeDailyDataType.saying => Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 24,
                  ),
                  child: Text(
                    text,
                    key: HomeDailyTextSheetKeys.text,
                    textAlign: TextAlign.center,
                    style: textTheme.displaySmall,
                  ),
                ),
              },
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 12,
                  children: [
                    FilledButton.tonalIcon(
                      key: HomeDailyTextSheetKeys.shareButtonKey,
                      onPressed: () {
                        AnalyticsService.I.track(DailyTextShare(type));
                        unawaited(
                          ref.read(shareServiceProvider).shareText(text),
                        );
                      },
                      icon: const Icon(Symbols.share),
                      label: Text(texts.dailySheet.share),
                    ),
                    if (type.canShowAnother)
                      FilledButton.icon(
                        key: HomeDailyTextSheetKeys.newItemButtonKey,
                        onPressed: () => homeCubit.showAnotherDailyText(type),
                        icon: const Icon(Symbols.refresh),
                        label: Text(texts.anotherDailyText(kind: type.label)),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

abstract final class HomeDailyTextSheetKeys extends WidgetKeys {
  static const Key title = ValueKey((HomeDailyTextSheetKeys, #title));
  static const Key text = ValueKey((HomeDailyTextSheetKeys, #text));
  static const Key shareButtonKey = ValueKey((
    HomeDailyTextSheetKeys,
    #shareButtonKey,
  ));
  static const Key newItemButtonKey = ValueKey((
    HomeDailyTextSheetKeys,
    #newItemButtonKey,
  ));
}
