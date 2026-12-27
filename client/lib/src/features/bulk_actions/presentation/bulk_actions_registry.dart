import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/bulk_action.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/send_sms_message_bulk_action.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/send_whatsapp_message_bulk_action.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable.dart';

class BulkActionsRegistry {
  static BulkActionsRegistry get I =>
      globalProviderContainer.read(bulkActionsRegistryProvider);

  static const BulkActionsRegistry standard = BulkActionsRegistry([
    SendWhatsappMessageBulkAction(),
    SendSmsMessageBulkAction(),
  ]);

  final List<BulkAction<Object?>> _actions;

  const BulkActionsRegistry(this._actions);

  List<BulkAction<Object?>> actionsApplicableToAnyOf(
    Iterable<Viewable> items,
  ) => _actions.where((action) => action.isApplicableToAnyOf(items)).toList();
}
