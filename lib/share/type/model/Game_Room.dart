class GameRoom {
  final String id;
  final String roomCode;
  final String difficulty;
  final int maxPlayers;
  final String mapSize;
  final bool gameStarted;

  GameRoom({
    required this.id,
    required this.roomCode,
    required this.difficulty,
    required this.maxPlayers,
    required this.mapSize,
    required this.gameStarted,
  });

  factory GameRoom.fromJson(Map<String, dynamic> json) => GameRoom(
    id: json['_id'],
    roomCode: json['roomCode'],
    difficulty: json['difficulty'],
    maxPlayers: json['maxPlayers'],
    mapSize: json['mapSize'],
    gameStarted: json['gameStarted'],
  );
}
