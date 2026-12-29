import 'package:church_admin/src/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../fakes/in_memory_auth_repository.dart';
import '../../../../utils.dart';
import '../../support/sign_in_fixture.dart';

void main() {
  setUpAll(SignInFixture.registerFallbackValues);

  tearDown(defaultTearDown);

  testWidgets('asking for a reset link mails it to the typed address and '
      'leaves only the way back', (tester) async {
    const email = 'email@example.com';
    final signIn = SignInFixture(InMemoryAuthRepository());
    await signIn.pumpScreen(tester, const ForgotPasswordScreen());

    await tester.enterText(
      find.byKey(ForgotPasswordScreenKeys.emailFieldKey),
      email,
    );
    await tester.tap(
      find.byKey(ForgotPasswordScreenKeys.sendResetLinkButtonKey),
    );
    await tester.pumpAndSettle();

    expect(signIn.accounts.passwordResetsSentTo, [email]);
    expect(find.byKey(ForgotPasswordScreenKeys.emailFieldKey), findsNothing);
    expect(
      find.byKey(ForgotPasswordScreenKeys.sendResetLinkButtonKey),
      findsNothing,
    );
    expect(find.byKey(ForgotPasswordScreenKeys.backButtonKey), findsOneWidget);
    signIn.close();
  });
}
