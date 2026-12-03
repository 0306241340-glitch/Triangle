import 'dart:async';

import 'package:do_vui_ai_thuong/services/friend_service.dart';
import 'package:do_vui_ai_thuong/services/pvp_social_service.dart';
import 'package:do_vui_ai_thuong/models/match_queue_model.dart';
import 'package:do_vui_ai_thuong/viewmodels/pvp_social_vm.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakePvpSocialService implements PvpSocialService {
  String? maBanBeDuocMoi;
  final StreamController<MatchQueueState> capNhatHangDoi =
      StreamController<MatchQueueState>.broadcast();
  MatchQueueState trangThaiHangDoi = const MatchQueueState(
    status: 'waiting',
    queueId: 'queue-new',
  );

  @override
  Future<String> inviteFriend(String maBanBe) async {
    maBanBeDuocMoi = maBanBe;
    return 'room-123';
  }

  @override
  Stream<MatchQueueState> watchQueue() => capNhatHangDoi.stream;

  @override
  Future<MatchQueueState> joinQueue() async => trangThaiHangDoi;

  @override
  Future<MatchQueueState> queueStatus() async => trangThaiHangDoi;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFriendService implements FriendService {
  @override
  String get currentUserId => 'player-1';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('returns the room so the inviter can join the waiting match', () async {
    final dichVuPvp = _FakePvpSocialService();
    final boDieuKhien = PvpSocialViewModel(
      pvpService: dichVuPvp,
      friendService: _FakeFriendService(),
    );
    addTearDown(boDieuKhien.dispose);

    final ketQua = await boDieuKhien.inviteFriend('friend-1');

    expect(dichVuPvp.maBanBeDuocMoi, 'friend-1');
    expect(ketQua.maPhong, 'room-123');
    expect(ketQua.thongBao, isNull);
  });

  test('ignores a stale room event when rejoining the queue', () async {
    final dichVuPvp = _FakePvpSocialService();
    final boDieuKhien = PvpSocialViewModel(
      pvpService: dichVuPvp,
      friendService: _FakeFriendService(),
    );
    addTearDown(dichVuPvp.capNhatHangDoi.close);
    addTearDown(boDieuKhien.dispose);

    var completed = false;
    final ketQuaDangCho = boDieuKhien.startQueue().then((ketQua) {
      completed = true;
      return ketQua;
    });
    await Future<void>.delayed(const Duration(milliseconds: 10));

    dichVuPvp.capNhatHangDoi.add(
      const MatchQueueState(status: 'in_room', roomId: 'old-room'),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(completed, isFalse);

    dichVuPvp.trangThaiHangDoi = const MatchQueueState(
      status: 'playing',
      roomId: 'new-room',
    );
    dichVuPvp.capNhatHangDoi.add(
      const MatchQueueState(status: 'in_room', roomId: 'new-room'),
    );

    final ketQua = await ketQuaDangCho.timeout(const Duration(seconds: 1));
    expect(ketQua.maPhong, 'new-room');
  });
}
