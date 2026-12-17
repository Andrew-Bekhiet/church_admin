/// A mark the Core took filled a drop of the day's water: the tree drinks,
/// once.
///
/// Two waterings are never equal, so a state that carries a new one is new
/// even when the day it shows is not, and the same drop filled again waters
/// again.
final class TreeWatering {
  /// The item whose drop was filled.
  final String itemKey;

  TreeWatering(this.itemKey);
}
