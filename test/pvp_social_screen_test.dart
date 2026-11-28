import 'dart:async';

import 'package:do_vui_ai_thuong/models/friend_model.dart';
import 'package:do_vui_ai_thuong/models/notification_model.dart';
import 'package:do_vui_ai_thuong/screens/pvp_social/pvp_social_screen.dart';
import 'package:do_vui_ai_thuong/services/friend_service.dart';
import 'package:do_vui_ai_thuong/services/pvp_social_service.dart';
import 'package:do_vui_ai_thuong/viewmodels/pvp_social_vm.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakePvpSocialService implements PvpSocialService {
  final StreamController<List<PvpInvitation>> invitations =
      StreamController<List<PvpInvitation>>.broadcast();

  @override
  Stream<List<PvpInvitation>> watchInvitations() => invitations.stream;

  @override
  Future<void> syncInvitations() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFriendService implements FriendService {
  @override
  String get currentUserId => 'player-1';

  @override
  Future<List<FriendRequest>> loadFriends() async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('shows an alert when an invitation arrives on another tab', (
    tester,
  ) async {
    final service = _FakePvpSocialService();
    final vm = PvpSocialViewModel(
      pvpService: service,
      friendService: _FakeFriendService(),
    );
    addTearDown(vm.dispose);
    addTearDown(service.invitations.close);

    await tester.pumpWidget(MaterialApp(home: PvpSocialScreen(vm: vm)));
    await tester.pumpAndSettle();

    service.invitations.add([]);
    await tester.pumpAndSettle();
    service.invitations.add([
      const PvpInvitation(
        roomId: 'room-1',
        notificationId: 'room-1',
        hostId: 'player-2',
        hostName: 'haha',
      ),
    ]);
    await tester.pumpAndSettle();

    expect(
      find.text('Bạn nhận được lời mời thách đấu từ haha.'),
      findsOneWidget,
    );
    expect(find.text('Xem'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.text('Xem'));
    await tester.pumpAndSettle();
    expect(find.text('haha'), findsOneWidget);
  });
}
