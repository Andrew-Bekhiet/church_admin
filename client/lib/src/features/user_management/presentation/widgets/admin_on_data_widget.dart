import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/admin_on_data_indicator.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/admin_on_service_widget.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

class AdminOnDataWidget extends StatelessWidget {
  final List<AdminOnData> adminOn;
  const AdminOnDataWidget({required this.adminOn, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).userManagement;
    final themeData = Theme.of(context);
    final textStyle = themeData.textTheme.titleSmall;

    final areas = adminOn.where((a) => a.area != null);
    final groupedServices = {
      for (final MapEntry(:key, :value)
          in adminOn.groupListsBy((a) => a.service).entries)
        if (key case final service?) service: value,
    }.entries;
    final groups = adminOn.where((a) => a.group != null);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          title: Text(
            texts.adminOnDataWidget.areasTitle,
            style: themeData.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: areas.isEmpty
              ? Text(
                  texts.adminOnDataWidget.areasEmpty,
                  style: textStyle,
                )
              : null,
        ),
        if (areas.isNotEmpty)
          Card.outlined(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            color: themeData.colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              side: BorderSide(color: themeData.colorScheme.outline),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final adminOnData in areas)
                  if (adminOnData.area case final area?)
                    ViewableObjectWidget(
                      area,
                      wrapInCard: false,
                      forceShowSecondLine: false,
                      trailing: AdminOnDataIndicator(
                        adminOnData: adminOnData,
                      ),
                    ),
              ],
            ),
          ),
        ListTile(
          title: Text(
            texts.adminOnDataWidget.servicesTitle,
            style: themeData.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: groupedServices.isEmpty
              ? Text(
                  texts.adminOnDataWidget.servicesEmpty,
                  style: textStyle,
                )
              : null,
        ),
        if (groupedServices.isNotEmpty)
          Card.outlined(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            color: themeData.colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              side: BorderSide(color: themeData.colorScheme.outline),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final MapEntry(:key, :value) in groupedServices)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: AdminOnServiceWidget(serviceData: (key, value)),
                  ),
              ],
            ),
          ),
        ListTile(
          title: Text(
            texts.adminOnDataWidget.groupsTitle,
            style: themeData.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: groups.isEmpty
              ? Text(
                  texts.adminOnDataWidget.groupsEmpty,
                  style: textStyle,
                )
              : null,
        ),
        if (groups.isNotEmpty)
          Card.outlined(
            color: themeData.colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              side: BorderSide(color: themeData.colorScheme.outline),
              borderRadius: BorderRadius.circular(16),
            ),
            margin: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final adminOnData in groups)
                  if (adminOnData.group case final group?)
                    ViewableObjectWidget(
                      group,
                      wrapInCard: false,
                      forceShowSecondLine: false,
                      trailing: AdminOnDataIndicator(adminOnData: adminOnData),
                    ),
              ],
            ),
          ),
      ],
    );
  }
}
