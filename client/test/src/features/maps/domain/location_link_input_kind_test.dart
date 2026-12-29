import 'package:church_admin/src/features/maps/domain/models/location_link_input_kind.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('A pasted location link is classified as', () {
    for (final (input, kind) in [
      (
        'https://www.google.com/maps/place/30.0444,31.2357',
        LocationLinkInputKind.url,
      ),
      ('https://maps.app.goo.gl/AbCdEf123', LocationLinkInputKind.shortLink),
      ('https://goo.gl/maps/AbCdEf123', LocationLinkInputKind.shortLink),
      ('https://maps.apple/p/0z5uq3vXkTor6w', LocationLinkInputKind.shortLink),
      ('https://maps.apple/', LocationLinkInputKind.url),
      ('https://maps.apple/p', LocationLinkInputKind.url),
      ('https://maps.apple/p/', LocationLinkInputKind.url),
      ('geo:30.0444,31.2357', LocationLinkInputKind.geo),
      ('7GXHX4HM+3J', LocationLinkInputKind.plusCode),
      ('X4HM+3J', LocationLinkInputKind.shortPlusCode),
      ('X4HM+3J Cairo', LocationLinkInputKind.shortPlusCode),
      ('my house', LocationLinkInputKind.other),
    ]) {
      test('${kind.name} when it is "$input"', () {
        expect(LocationLinkInputKind.of(input), kind);
      });
    }
  });
}
