import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/data_entry/domain/models/address.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';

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
