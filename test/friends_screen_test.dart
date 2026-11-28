import 'package:do_vui_ai_thuong/models/friend_model.dart';
import 'package:do_vui_ai_thuong/screens/home_profile/friends_screen.dart';
import 'package:do_vui_ai_thuong/services/friend_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeFriendService implements FriendService {
  final List<String> sentRequests = [];

  @override
  String get currentUserId => 'current-user';

  @override
  Future<PublicProfile> loadMyProfile() async => const PublicProfile(
    uid: 'current-user',
    userCode: 'CUR123',
    displayName: 'Current user',
    avatarUrl: '',
  );

  @override
  Future<List<FriendRequest>> loadFriends() async => [];

  @override
  Future<List<FriendRequest>> loadRequests({required bool laLoiMoiDen}) async =>
      laLoiMoiDen
      ? []
      : sentRequests
            .map(
              (uid) => FriendRequest(
                id: 'request-$uid',
                userId: 'current-user',
                friendId: uid,
                status: 'pending',
              ),
            )
            .toList();

  @override
  Future<List<PublicProfile>> searchUsers(String tuKhoa) async => [
    const PublicProfile(
      uid: 'player-2',
      userCode: 'PLY456',
      displayName: 'Player 2',
      avatarUrl: '',
    ),
  ];

  @override
  Future<void> sendRequest(String maNguoiNhan) async {
    sentRequests.add(maNguoiNhan);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('changes the add-friend button to sent after sending request', (
    tester,
  ) async {
    final service = _FakeFriendService();
    await tester.pumpWidget(
      MaterialApp(home: FriendsScreen(service: service, initialTab: 2)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'PLY456');
    await tester.tap(find.byTooltip('Tìm kiếm'));
    await tester.pumpAndSettle();
    expect(find.text('Kết bạn'), findsOneWidget);

    await tester.tap(find.text('Kết bạn'));
    await tester.pumpAndSettle();

    expect(service.sentRequests, ['player-2']);
    expect(find.text('Đã gửi'), findsOneWidget);
    expect(find.text('Kết bạn'), findsNothing);
  });
}
