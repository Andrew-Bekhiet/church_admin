part of 'package:church_admin/src/core/services/router/app_route.dart';

/// Opened from the servant's own rule; it closes with the saved items. It has
/// no session gate of its own, which would drop his edits with the editor.
class OwnItemsRoute extends HomeChildRoute {
  static const String routePath = '/servant_own_items';

  final String profileId;

  /// The item to open once his items are read.
  final String? itemKey;

  @override
  String get path => routePath;

  @override
  List<Object?> get props => [profileId, itemKey];

  const OwnItemsRoute({required this.profileId, this.itemKey});

  @override
  Widget build(BuildContext context) {
    return OwnItemsScreen(
      profileId: profileId,
      itemKey: itemKey,
      onSaved: (saved) {
        final router = context.router<AppRoute>();
        // He may have left already: a pop now would close his rule.
        if (router.stack.last == this) unawaited(router.pop(saved));
      },
    );
  }
}
