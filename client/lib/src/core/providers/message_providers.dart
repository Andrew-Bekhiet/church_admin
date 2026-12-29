import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/sms_composer_api.g.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/bulk_actions_registry.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/send_sms_message_bulk_action.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/send_whatsapp_message_bulk_action.dart';
import 'package:riverpod/riverpod.dart';

final smsComposerApiProvider = Provider<SmsComposerApi>(
  (_) => SmsComposerApi(),
);

final bulkActionsRegistryProvider = Provider<BulkActionsRegistry>(
  (ref) => BulkActionsRegistry([
    SendWhatsappMessageBulkAction(
      launcherService: ref.watch(launcherServiceProvider),
      phoneNumberService: ref.watch(phoneNumberServiceProvider),
      smsComposerApi: ref.watch(smsComposerApiProvider),
      platform: ref.watch(currentPlatformServiceProvider),
    ),
    SendSmsMessageBulkAction(
      launcherService: ref.watch(launcherServiceProvider),
      phoneNumberService: ref.watch(phoneNumberServiceProvider),
      smsComposerApi: ref.watch(smsComposerApiProvider),
      platform: ref.watch(currentPlatformServiceProvider),
    ),
  ]),
);
