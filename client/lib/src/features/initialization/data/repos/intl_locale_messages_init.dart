import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';
import 'package:timeago/timeago.dart';

class IntlLocaleMessagesInit implements Initializer {
  const IntlLocaleMessagesInit();

  @override
  Future<void> initialize() async {
    setLocaleMessages('ar', ArMessages());
    setDefaultLocale('ar');
  }
}
