import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/presentation/utils/service_permission_description.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/admin_on_data_indicator.dart';
import 'package:material_ui/material_ui.dart';

class AdminOnServiceWidget extends StatelessWidget {
  final (Service, List<AdminOnData>) serviceData;

  final Widget Function(BuildContext, ViewableWithID)? trailingBuilder;
  final void Function(ViewableWithID)? onTap;

  const AdminOnServiceWidget({
    required this.serviceData,
    this.trailingBuilder,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ViewableObjectWidget(
          serviceData.$1,
          forceShowSecondLine: false,
          wrapInCard: false,
          onTap: onTap,
          trailing: trailingBuilder?.call(context, serviceData.$1),
        ),
        if (serviceData.$2.any(
          (p) =>
              (p.classes.isEmpty && trailingBuilder == null) ||
              p.classes.isNotEmpty,
        ))
          const Divider(thickness: 2),
        for (final adminOnData in serviceData.$2)
          if (adminOnData.classes.isEmpty && trailingBuilder == null)
            Padding(
              padding: const EdgeInsets.only(right: 26),
              child: Card.outlined(
                color: theme.colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: theme.colorScheme.outline),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  title: Text(
                    adminOnData.servicePermissionIn(Translations.of(context)),
                  ),
                  dense: true,
                  trailing: AdminOnDataIndicator(adminOnData: adminOnData),
                ),
              ),
            )
          else
            for (final class$ in adminOnData.classes)
              Padding(
                padding: const EdgeInsets.only(right: 26),
                child: Card.outlined(
                  color: theme.colorScheme.surfaceContainerLow,
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: theme.colorScheme.outline),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ViewableObjectWidget(
                    class$,
                    isDense: true,
                    forceShowSecondLine: false,
                    wrapInCard: false,
                    onTap: onTap,
                    trailing: switch (trailingBuilder) {
                      final buildTrailing? => buildTrailing(context, class$),
                      null => AdminOnDataIndicator(adminOnData: adminOnData),
                    },
                  ),
                ),
              ),
      ],
    );
  }
}
