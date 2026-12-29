import 'package:church_admin/src/core/domain/entity/viewable.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/tabbed_total_count_label.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/total_count_label.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../material_ui_test_app.dart';
import '../../../../shown_texts.dart';

class _CountedList extends Fake
    implements ViewableObjectListController<Viewable> {
  final int? _count;

  @override
  Stream<int?> get totalCountStream => Stream.value(_count);

  _CountedList(this._count);
}

void main() {
  late TabController tabs;

  setUp(() => tabs = TabController(length: 2, vsync: const TestVSync()));

  tearDown(() => tabs.dispose());

  Future<void> pumpLabel(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialUiTestApp(
        child: TabbedTotalCountLabel(
          tabController: tabs,
          unitByController: {
            _CountedList(null): 'عائلة',
            _CountedList(250): 'مخدوم',
          },
        ),
      ),
    );
    tabs.index = 1;
    await tester.pumpAndSettle();
  }

  testWidgets("a tab's total is in Arabic digits", (tester) async {
    await pumpLabel(tester);

    expect(tester.textIn(find.byKey(TotalCountLabelKeys.count)), '٢٥٠ مخدوم');
  });

  testWidgets('a total that is not known yet shows nothing', (tester) async {
    await pumpLabel(tester);
    tabs.index = 0;
    await tester.pumpAndSettle();

    expect(tester.textIn(find.byKey(TotalCountLabelKeys.count)), isEmpty);
  });
}
