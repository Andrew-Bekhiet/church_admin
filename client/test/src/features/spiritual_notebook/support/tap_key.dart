import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

extension TapKey on WidgetTester {
  /// Scrolls to [key], taps it and waits for what that starts.
  Future<void> tapKey(Key key) async {
    await ensureVisible(find.byKey(key));
    await pumpAndSettle();
    await tap(find.byKey(key));
    await pumpAndSettle();
  }
}
