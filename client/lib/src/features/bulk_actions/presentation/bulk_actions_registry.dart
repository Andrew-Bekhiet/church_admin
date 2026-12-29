import 'package:church_admin/church_admin.dart';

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
