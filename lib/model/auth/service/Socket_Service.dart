import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService {
  IO.Socket? _socket;

  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  void Function(String event, dynamic data)? onEvent;
  void Function()? onKick;

  Map<String, dynamic>? _lastSessionCreated;
  void Function(Map<String, dynamic> session)? onSessionCreated;

  void connect({required String serverUrl, required String token}) {
    if (_socket != null && _socket!.connected) {
      print('Socket already connected');
      return;
    }

    _socket = IO.io(
      serverUrl,
      IO.OptionBuilder().setTransports(['websocket']).enableForceNew().setAuth({
        'token': token,
      }).build(),
    );

    _socket!.onConnect((_) {
      print('✅ Connected: ${_socket!.id}');
      onEvent?.call('connect', _socket!.id);
    });

    _socket!.onReconnect((_) {
      print('🔄 Reconnected');
      onEvent?.call('connect', _socket!.id);
    });

    _socket!.onDisconnect((reason) {
      print('🔌 Disconnected: $reason');
      onEvent?.call('disconnect', reason);
    });

    _socket!.onConnectError((error) {
      print('⛔ Connect error: $error');
      onEvent?.call('connect_error', error);
    });

    _socket!.on('kicked', (data) {
      print('⚠️ Kicked: $data');
      onKick?.call();
    });

    _socket!.on('session_created', (data) {
      print('📣 session_created: $data');

      // Lưu trữ session để UI có thể lấy ngay
      _lastSessionCreated = Map<String, dynamic>.from(data);

      // Gọi callback nếu UI đã set
      if (onSessionCreated != null) {
        onSessionCreated!(_lastSessionCreated!);
      }

      // Đồng thời gọi onEvent chung
      if (onEvent != null) {
        onEvent!('session_created', data);
      }
    });

    // Lắng nghe các event
    const events = [
      'lobby_update',
      // 'session_created',
      'round_started',
      'round_finished',
      'user_joined',
      'user_left',
      'session_abandoned',
      'round_progress',
      'countdown',
      'kicked',
    ];

    for (final event in events) {
      _socket!.on(event, (data) {
        print('📣 $event: $data');
        if (onEvent != null) {
          onEvent!(event, data);
        }
      });
    }
  }

  Map<String, dynamic>? get lastSessionCreated => _lastSessionCreated;

  void subscribeSessionCreated(void Function(Map<String, dynamic>) cb) {
    onSessionCreated = cb;
    if (_lastSessionCreated != null) {
      cb(_lastSessionCreated!); // replay ngay
    }
  }

  void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }

  void emit(String event, dynamic data, [Function? callback]) {
    if (_socket == null || !_socket!.connected) {
      print('Socket not connected');
      return;
    }
    _socket!.emitWithAck(
      event,
      data,
      ack: (response) {
        print('emit ack for $event: $response');
        if (callback != null) callback(response);
      },
    );
  }

  // Các hàm tiện ích gọi emit các event:

  /// Tạo lobby (host)
  void lobbyCreate({
    required String roomCode,
    required int targetPlayers,
    int? totalRounds,
    String? pass,
    Function? callback,
  }) {
    final payload = {
      'roomCode': roomCode,
      'targetPlayers': targetPlayers,
      if (totalRounds != null) 'totalRounds': totalRounds,
      if (pass != null && pass.isNotEmpty) 'pass': pass,
    };
    print('📤 Emit lobby_create: $payload');
    emit('lobby_create', payload, callback);
  }

  /// Lấy danh sách lobby đang chờ (có filter optional)
  void lobbyList({
    String roomCode = '',
    String difficulty = '',
    int? numOfPlayer,
    Function? callback,
  }) {
    final payload = {
      'roomCode': roomCode,
      'difficulty': difficulty,
      if (numOfPlayer != null) 'numOfPlayer': numOfPlayer,
    };

    print('📤 Emit lobby_list: $payload');
    emit('lobby_list', payload, callback);
  }

  /// Vào lobby đã chọn
  void lobbyJoin({required String lobbyId, String? pass, Function? callback}) {
    emit('lobby_join', {
      'lobbyId': lobbyId,
      if (pass != null && pass.isNotEmpty) 'pass': pass,
    }, callback);
  }

  /// Rời lobby đã chọn
  void lobbyLeave({required String lobbyId, Function? callback}) {
    emit('lobby_leave', {'lobbyId': lobbyId}, callback);
  }

  void userReadyRoom({
    required String gameroom,
    required int numOfPlayer,
    required String pass,
    Function? callback,
  }) {
    emit('user_ready_room', {
      'gameroom': gameroom,
      'numOfPlayer': numOfPlayer,
      'pass': pass,
    }, callback);
  }

  void userCancelReady({required String gameroom, Function? callback}) {
    emit('user_cancel_ready', {'gameroom': gameroom}, callback);
  }

  void joinSession({required String sessionId, Function? callback}) {
    emit('join_session', {'sessionId': sessionId}, callback);
  }

  void endRound({
    required String sessionId,
    required int roundNo,
    Function? callback,
  }) {
    emit('end_round', {'sessionId': sessionId, 'roundNo': roundNo}, callback);
  }

  void submitAnswer({
    required String sessionId,
    required int roundNo,
    required int answerNumber,
    Function? callback,
  }) {
    print(
      '[submitAnswer] Sending answer: '
      'sessionId=$sessionId, '
      'roundNo=$roundNo, '
      'answerNumber=$answerNumber',
    );
    if (callback != null) {
      print('[submitAnswer] Callback is provided.');
    } else {
      print('[submitAnswer] No callback provided.');
    }
    emit('submit_answer', {
      'sessionId': sessionId,
      'roundNo': roundNo,
      'answerNumber': answerNumber,
    }, callback);
  }
}
