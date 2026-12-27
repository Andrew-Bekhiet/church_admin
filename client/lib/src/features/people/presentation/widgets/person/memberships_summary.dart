import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:material_ui/material_ui.dart';

class MembershipsSummary extends StatelessWidget {
  final List<Service> services;

  const MembershipsSummary({required this.services, super.key});

  @override
  Widget build(BuildContext context) {
    if (services.isEmpty) {
      return Text(
        Translations.of(context).people.membershipsSummary.empty,
        key: MembershipsSummaryKeys.empty,
      );
    }

    return ExcludeFocus(
      child: IgnorePointer(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final service in services) ...[
              ViewableObjectWidget(
                service,
                isDense: true,
                forceShowSecondLine: false,
              ),
              for (final group in service.groups ?? <Group>[])
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 26),
                  child: Card(
                    elevation: 0,
                    child: ViewableObjectWidget(
                      group,
                      isDense: true,
                      forceShowSecondLine: false,
                      wrapInCard: false,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

abstract final class MembershipsSummaryKeys extends WidgetKeys {
  static const Key empty = ValueKey((MembershipsSummaryKeys, #empty));
}
