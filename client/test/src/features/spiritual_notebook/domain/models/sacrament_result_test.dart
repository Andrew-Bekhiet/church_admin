import 'package:church_admin/src/features/spiritual_notebook/domain/models/claim_code_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/sacrament_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SacramentResult', () {
    test('reads every field of the sacrament the Core recorded', () {
      expect(
        SacramentResult.fromJson(const {
          'kind': 'communion',
          'date': '2026-12-01',
          'source': 'servant',
          'last_confession': '2026-11-20',
          'last_communion': '2026-12-01',
        }),
        const SacramentResult(
          kind: 'communion',
          date: '2026-12-01',
          source: 'servant',
          lastConfession: '2026-11-20',
          lastCommunion: '2026-12-01',
        ),
      );
    });

    test('a sacrament the Core answers with no fields was recorded by the '
        'servant himself', () {
      expect(
        SacramentResult.fromJson(const {}),
        const SacramentResult(kind: '', date: '', source: 'self'),
      );
    });
  });

  group('ClaimCodeResult', () {
    test('reads the code and when it ends', () {
      expect(
        ClaimCodeResult.fromJson(const {
          'code': '123456',
          'expires_at': '2026-12-01T10:00:00Z',
        }),
        ClaimCodeResult(
          code: '123456',
          expiresAt: DateTime.utc(2026, 12, 1, 10),
        ),
      );
    });

    test('a code with no fields, or an end that is not a time, reads as '
        'none', () {
      expect(
        ClaimCodeResult.fromJson(const {'expires_at': 'soon'}),
        const ClaimCodeResult(code: ''),
      );
    });
  });
}
