import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  FollowerView follower(
    String name, {
    CoreServantPermission permission = CoreServantPermission.view,
  }) => FollowerView(
    name: name,
    role: FollowerRole.servant,
    permissions: [permission],
  );

  String told(List<FollowerView> followers) =>
      AnswerFollowersLoaded(followers).inWordsFor(AnswerVisibility.shared);

  test('says nobody sees it when the followers only set his rule', () {
    expect(
      told([follower('فادي', permission: CoreServantPermission.setRule)]),
      'بتوصل لخدامك، ومفيش حد بيشوف نوتتك دلوقتي',
    );
  });

  test('counts a reader the Core sends without a name', () {
    expect(told([follower('')]), 'بتوصل لخدامك، خادم هيقراها');
    expect(
      told([follower('مينا'), follower('')]),
      'بتوصل لخدامك، مينا وخادم كمان هيقروها',
    );
    expect(
      told([follower(''), follower(' ')]),
      'بتوصل لخدامك، خادمين هيقروها',
    );
  });
}
