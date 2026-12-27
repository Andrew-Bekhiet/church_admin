import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin/src/features/places/domain/models/address.dart';
import 'package:church_admin/src/features/places/domain/models/street.dart';

abstract interface class Geocoder {
  static Geocoder get I => globalProviderContainer.read(geocoderProvider);

  Future<Address?> addressAt(Point location);

  Future<Point?> locationFromStreetAddress({
    required String houseCode,
    required Street street,
    required String countryIsoCode,
  });

  Future<Point?> locationOfPlace(String placeName);
}
