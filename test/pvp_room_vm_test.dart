import 'dart:async';

import 'package:do_vui_ai_thuong/models/room_model.dart';
import 'package:do_vui_ai_thuong/services/pvp_social_service.dart';
import 'package:do_vui_ai_thuong/viewmodels/pvp_social_vm.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakePvpSocialService implements PvpSocialService {
  final StreamController<PvpRoom> roomUpdates =
      StreamController<PvpRoom>.broadcast();
  final Completer<PvpRoom> roomLoad = Completer<PvpRoom>();

  @override
  String get currentUserId => 'host-1';

  @override
  Stream<PvpRoom> watchRoom(String roomId) => roomUpdates.stream;

  @override
  Future<PvpRoom> loadRoom(String roomId) => roomLoad.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PvpRoom _room(String status) => PvpRoom(
  id: 'room-1',
  status: status,
  hostId: 'host-1',
  guestId: 'guest-1',
  hostName: 'Host',
  guestName: 'Guest',
  hostScore: 0,
  guestScore: 0,
  questionIndex: 0,
  questionCount: 10,
  questionSeconds: 15,
  questionStartTime: null,
  question: null,
  myAnswered: false,
  opponentAnswered: false,
  winnerId: null,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'does not replace a newer realtime room update with a stale load',
    () async {
      final service = _FakePvpSocialService();
      final viewModel = PvpRoomViewModel(roomId: 'room-1', service: service);
      addTearDown(viewModel.dispose);
      addTearDown(service.roomUpdates.close);

      viewModel.init();
      service.roomUpdates.add(_room('cancelled'));
      await Future<void>.delayed(Duration.zero);
      service.roomLoad.complete(_room('waiting'));
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.phong?.status, 'cancelled');
    },
  );
}
