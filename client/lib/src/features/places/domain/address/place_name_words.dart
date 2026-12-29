/// The words that names of places already carry, cut so that an address does not
/// say them twice.
abstract final class PlaceNameWords {
  static final RegExp street = RegExp('شارع|الشارع');
  static final RegExp district = RegExp('حي|الحي|حى|الحى');
}
