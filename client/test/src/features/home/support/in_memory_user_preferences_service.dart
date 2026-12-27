import 'package:church_admin/src/features/home/domain/models/home_mode.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
import 'package:mocktail/mocktail.dart';

class InMemoryUserPreferencesService extends Mock
    implements UserPreferencesService {
  @override
  HomeMode? lastHomeMode;

  InMemoryUserPreferencesService({this.lastHomeMode});

  @override
  Future<void> setLastHomeMode(HomeMode? value) async {
    lastHomeMode = value;
  }
}
