import 'package:church_admin/src/core/providers.dart';
import 'package:mockito/mockito.dart';
import 'package:mocktail/mocktail.dart';

void defaultTearDown() {
  resetGlobalProviderContainer();
  resetMockitoState();
  resetMocktailState();
}
