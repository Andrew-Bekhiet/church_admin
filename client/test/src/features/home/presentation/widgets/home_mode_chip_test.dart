import 'package:church_admin/src/features/home/presentation/widgets/home_mode_chip.dart';
import 'package:church_admin/src/features/user_management/domain/models/home_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/home_widget_pump.dart';

void main() {
  const mode = HomeMode.sundaySchool;

  testWidgets('shows the icon of the current mode', (tester) async {
    await HomeWidgetPump.pump(
      tester,
      HomeModeChip(mode: mode, onPressed: () {}),
    );

    expect(
      tester.widget<Icon>(find.byKey(HomeModeChipKeys.modeIcon)).icon,
      mode.icon,
    );
  });

  testWidgets('is exposed to accessibility as a button naming the other mode', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await HomeWidgetPump.pump(
      tester,
      HomeModeChip(mode: mode, onPressed: () {}),
    );

    expect(
      tester.getSemantics(find.byType(ActionChip)),
      isSemantics(
        isButton: true,
        hasTapAction: true,
        label: mode.label,
        tooltip: 'تبديل إلى ${mode.other.label}',
      ),
    );
    handle.dispose();
  });
}
