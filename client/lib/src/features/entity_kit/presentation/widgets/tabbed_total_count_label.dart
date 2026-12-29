import 'package:church_admin/src/core/domain/entity/viewable.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/utils/value_listenable_as_stream.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/total_count_label.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';

class TabbedTotalCountLabel extends StatelessWidget {
  final TabController tabController;
  final Map<ViewableObjectListController<Viewable>, String> unitByController;

  const TabbedTotalCountLabel({
    required this.tabController,
    required this.unitByController,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = unitByController.entries.toList();

    return TotalCountLabel(
      countStream: switch (tabController.animation) {
        final animation? => animation.asStream().switchMap((index) {
          final MapEntry(key: controller, value: unit) = tabs[index.round()];

          return controller.totalCountStream.map(
            (count) => count == null ? null : '${count.inArabicDigits} $unit',
          );
        }),
        null => const Stream.empty(),
      },
    );
  }
}
