import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:testdemo/model/auth/service/Game_Room_Service.dart';
import 'package:testdemo/model/auth/state/User_Provider.dart';
import 'package:testdemo/model/home/screens/Lobby_List_Screen.dart';
import 'package:testdemo/share/type/model/Game_Room.dart';

class GameLobbyRoomScreen extends StatefulWidget {
  const GameLobbyRoomScreen({super.key});

  @override
  State<GameLobbyRoomScreen> createState() => _GameLobbyRoomScreenState();
}

class _GameLobbyRoomScreenState extends State<GameLobbyRoomScreen> {
  List<GameRoom> rooms = [];
  bool loading = false;
  int page = 1;

  // Filter có thể bổ sung theo ý muốn
  final difficultyController = TextEditingController();
  final maxPlayersController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadRooms();
  }

  Future<void> _loadRooms() async {
    setState(() => loading = true);
    final token = context.read<UserProvider>().accessToken!;
    try {
      final list = await GameRoomService().fetchPublicRooms(
        token: token,
        page: page,
        difficulty: difficultyController.text,
        maxPlayers: int.tryParse(maxPlayersController.text),
      );
      setState(() {
        rooms = list;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi tải phòng: $e')));
    } finally {
      setState(() => loading = false);
    }
  }

  void _onRoomSelected(GameRoom room) {
    context.push('/lobby-list', extra: room.roomCode);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chọn chế độ chơi')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Filter đơn giản
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: difficultyController,
                    decoration: const InputDecoration(
                      labelText: 'Độ khó (ví dụ: Siêu Cấp, Dễ)',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 100,
                  child: TextField(
                    controller: maxPlayersController,
                    decoration: const InputDecoration(labelText: 'Sức chứa'),
                    keyboardType: TextInputType.number,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _loadRooms,
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (loading) const Center(child: CircularProgressIndicator()),
            if (!loading && rooms.isEmpty) const Text('Không có phòng nào'),
            if (!loading)
              Expanded(
                child: ListView.separated(
                  itemCount: rooms.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, index) {
                    final room = rooms[index];
                    return ListTile(
                      title: Text(room.roomCode),
                      subtitle: Text(
                        'Độ khó: ${room.difficulty} - Sức chứa: ${room.maxPlayers} - Map: ${room.mapSize}',
                      ),
                      trailing:
                          room.gameStarted
                              ? const Chip(label: Text('Đang chơi'))
                              : const Chip(label: Text('Chọn')),
                      onTap: () => _onRoomSelected(room),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
