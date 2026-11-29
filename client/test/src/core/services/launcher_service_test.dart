import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

void main() {
  late UrlLauncherPlatform originalPlatform;
  late MockUrlLauncherPlatform platform;

  setUpAll(() => registerFallbackValue(const LaunchOptions()));

  setUp(() {
    originalPlatform = UrlLauncherPlatform.instance;
    platform = MockUrlLauncherPlatform();
    when(() => platform.launchUrl(any(), any())).thenAnswer((_) async => true);
    UrlLauncherPlatform.instance = platform;
  });

  tearDown(() => UrlLauncherPlatform.instance = originalPlatform);

  group(
    'Launcher Service =>',
    () {
      test(
        'launchUrl',
        () async {
          final url = Uri.parse('https://example.com/path?query=1#fragment');

          await LauncherService().launchUrl(url);

          verify(() => platform.launchUrl(url.toString(), any()));
        },
      );

      test(
        'launchSMSChat',
        () async {
          const phoneNumber = '+1234567890';

          await LauncherService().launchSMSChat(phoneNumber);

          verify(
            () => platform.launchUrl(
              Uri.parse('sms:$phoneNumber').toString(),
              any(),
            ),
          );
        },
      );

      test(
        'launchSMSChat keeps the spaces of the message as %20, never +',
        () async {
          const phoneNumber = '+201001234567';
          const message = 'كل سنة وانت طيب';

          await LauncherService().launchSMSChat(phoneNumber, text: message);

          verify(
            () => platform.launchUrl(
              'sms:$phoneNumber?body=${Uri.encodeComponent(message)}',
              any(),
            ),
          );
        },
      );

      test(
        'launchPhoneCall',
        () async {
          const phoneNumber = '+1234567890';

          await LauncherService().launchCall(phoneNumber);

          verify(
            () => platform.launchUrl(
              Uri.parse('tel:$phoneNumber').toString(),
              any(),
            ),
          );
        },
      );

      test(
        'launchWhatsappChat',
        () async {
          const phoneNumber = '1234567890';

          await LauncherService().launchWhatsappChat(phoneNumber);

          verify(
            () => platform.launchUrl(
              Uri.parse('whatsapp://send?phone=%2B$phoneNumber').toString(),
              any(),
            ),
          );
        },
      );

      test(
        'launchWhatsappChat sends one plus for an internationally formatted '
        'phone',
        () async {
          const phoneNumber = '+201001234567';

          await LauncherService().launchWhatsappChat(phoneNumber);

          verify(
            () => platform.launchUrl(
              'whatsapp://send?phone=%2B201001234567',
              any(),
            ),
          );
        },
      );
    },
  );
}

class MockUrlLauncherPlatform extends Mock
    with MockPlatformInterfaceMixin
    implements UrlLauncherPlatform {}
