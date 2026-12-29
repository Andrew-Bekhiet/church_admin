import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request_field.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EditRequest', () {
    test('reads every field of the edit request the Core answers', () {
      final request = EditRequest.fromJson(const {
        'id': 'er-1',
        'person_ref': '5512',
        'display_name': 'بيتر مينا',
        'state': 'approved',
        'changes': {'name': 'بيتر مينا عادل', 'phone': null},
        'current': {'name': 'بيتر مينا'},
        'note': 'اسمي غلط',
        'applied_in': 'church_admin',
        'reason': 'تمام',
        'created_at': '2026-12-07T18:02:11Z',
      });

      expect(
        request,
        EditRequest(
          id: 'er-1',
          personRef: '5512',
          displayName: 'بيتر مينا',
          state: 'approved',
          changes: const {
            EditRequestField.name: 'بيتر مينا عادل',
            EditRequestField.phone: null,
          },
          current: const {EditRequestField.name: 'بيتر مينا'},
          note: 'اسمي غلط',
          appliedIn: 'church_admin',
          reason: 'تمام',
          createdAt: DateTime.utc(2026, 12, 7, 18, 2, 11),
        ),
      );
    });

    test('an edit request the Core answers with no fields is pending and '
        'asks for nothing', () {
      expect(
        EditRequest.fromJson(const {}),
        const EditRequest(
          id: '',
          personRef: '',
          displayName: '',
          state: 'pending',
          changes: {},
          current: {},
        ),
      );
    });

    test('a field this version does not know is left out, and changes of '
        'the wrong shape or a time that is not a time read as none', () {
      final request = EditRequest.fromJson(const {
        'changes': {'nickname': 'بيبو', 'gender': 'male'},
        'current': ['name'],
        'created_at': 'yesterday',
      });

      expect(request.changes, {EditRequestField.gender: 'male'});
      expect(request.current, isEmpty);
      expect(request.createdAt, isNull);
    });
  });
}
