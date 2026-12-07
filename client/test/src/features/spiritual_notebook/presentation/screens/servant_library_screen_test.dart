import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../utils.dart';
import '../../support/pump_spiritual_notebook.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

void main() {
  late MockCoreSupervisionApi supervisionApi;

  setUp(() {
    supervisionApi = MockCoreSupervisionApi();
    final authBloc = MockAuthBloc();
    when(() => authBloc.currentUserData).thenReturn(
      const User(
        uid: 'servant-id',
        name: 'خادم',
        permissions: PermissionsSet.fromSet({UserPermission.approved}),
      ),
    );
    when(
      () => supervisionApi.getLibraryBooks(),
    ).thenThrow(const CoreFeatureDisabledException(message: ''));
    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(authBloc),
      coreSupervisionApiProvider.overrideWithValue(supervisionApi),
    ]);
  });
  tearDown(defaultTearDown);

  testWidgets('a library that is off for the servant hides itself', (
    tester,
  ) async {
    bool isHidden = false;

    await SpiritualNotebookTestApp.pump(
      tester,
      ServantLibraryScreen(
        onFeatureDisabled: () {
          isHidden = true;
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(isHidden, isTrue);
  });
}
