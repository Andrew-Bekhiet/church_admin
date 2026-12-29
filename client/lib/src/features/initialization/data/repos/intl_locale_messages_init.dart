import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';
import 'package:riverpod/riverpod.dart';
import 'package:timeago/timeago.dart';

class IntlLocaleMessagesInit implements Initializer {
  const IntlLocaleMessagesInit();

  @override
  Future<void> initialize(Ref ref) async {
    setLocaleMessages('ar', ArMessages());
    setDefaultLocale('ar');
  }
}
