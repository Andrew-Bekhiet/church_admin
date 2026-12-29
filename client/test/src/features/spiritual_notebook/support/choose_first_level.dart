import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_level_dialog.dart';
import 'package:flutter_test/flutter_test.dart';

extension ChooseFirstLevel on WidgetTester {
  /// Picks level 1, part 1 in the open level dialog, which starts with
  /// nothing chosen for a person whose level is not known.
  Future<void> chooseFirstLevel() async {
    for (final (field, option) in [
      (
        ServantLevelDialogKeys.levelField,
        ServantLevelDialogKeys.levelOptionFor,
      ),
      (ServantLevelDialogKeys.partField, ServantLevelDialogKeys.partOptionFor),
    ]) {
      await tap(find.byKey(field));
      await pumpAndSettle();
      await tap(find.byKey(option(1)).last);
      await pumpAndSettle();
    }
  }
}
