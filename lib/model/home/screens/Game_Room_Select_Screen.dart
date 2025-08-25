import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:testdemo/model/auth/service/Game_Room_Service.dart';
import 'package:testdemo/model/auth/state/Sound_Provider.dart';
import 'package:testdemo/model/auth/state/User_Provider.dart';
import 'package:testdemo/model/home/screens/Lobby_Create_Screen.dart';
import 'package:testdemo/share/type/model/Game_Room.dart';

class GameRoomSelectScreen extends StatefulWidget {
  const GameRoomSelectScreen({super.key});

  @override
  State<GameRoomSelectScreen> createState() => _GameRoomSelectScreenState();
}

class _GameRoomSelectScreenState extends State<GameRoomSelectScreen> {
  List<GameRoom> rooms = [];
  bool loading = false;
  int page = 1;
  double _scale = 1.0;
  double _leadingScale = 1.0;
  double _actionScale = 1.0;
  int? _pressedIndex;
  bool _isMuted = false;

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
    final token = context.read<UserProvider>().accessToken!;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => LobbyCreateScreen(jwtToken: token, roomCode: room.roomCode),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    double modeWidth = screenWidth * 0.9;
    if (modeWidth > 400) {
      modeWidth = 400;
    }
    double fourWidth = screenWidth * 0.4;
    if (fourWidth > 250) {
      fourWidth = 250;
    }
    double threeWidth = screenWidth * 0.3;
    if (threeWidth > 230) {
      threeWidth = 230;
    }
    double sixWidth = screenWidth * 0.6;
    if (sixWidth > 300) {
      sixWidth = 300;
    }
    double eightWidth = screenWidth * 0.9;
    if (eightWidth > 400) {
      eightWidth = 400;
    }
    double sixHeight = screenHeight * 0.5;
    if (sixHeight > 1300) {
      sixHeight = 1300;
    }
    double eightHeight = screenHeight * 0.9;
    if (eightHeight > 1800) {
      eightHeight = 1800;
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: InkWell(
          borderRadius: BorderRadius.circular(8),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          onTap: () => Navigator.pop(context),
          onHighlightChanged: (isPressed) {
            setState(() => _leadingScale = isPressed ? 0.8 : 1.0);
          },
          child: AnimatedScale(
            scale: _leadingScale,
            duration: const Duration(milliseconds: 50),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Image.asset('assets/png/back.png', fit: BoxFit.contain),
            ),
          ),
        ),
        actions: [
          Consumer<SoundProvider>(
            builder: (context, soundProvider, _) {
              return InkWell(
                borderRadius: BorderRadius.circular(8),
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () {
                  soundProvider.toggleMute(); // chỉ gọi Provider
                },
                onHighlightChanged: (isPressed) {
                  setState(() => _actionScale = isPressed ? 0.8 : 1.0);
                },
                child: AnimatedScale(
                  scale: _actionScale,
                  duration: const Duration(milliseconds: 50),
                  child: Image.asset(
                    soundProvider.isMuted
                        ? 'assets/png/novolum.png' // khi mute
                        : 'assets/png/volum.png', // khi có âm
                    fit: BoxFit.contain,
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset("assets/png/banner.png", fit: BoxFit.cover),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: kToolbarHeight + MediaQuery.of(context).padding.top - 3,
              left: 16,
              right: 16,
              bottom: 0,
            ),
            child: Column(
              children: [
                // filter
                Row(
                  children: [
                    // mode filter
                    Expanded(
                      child: Container(
                        width: fourWidth,
                        decoration: const BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage('assets/png/text.png'),
                            fit: BoxFit.fill,
                          ),
                        ),
                        child: TextField(
                          controller: difficultyController,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Mode game',
                            hintStyle: TextStyle(
                              color: Colors.black54,
                              fontWeight: FontWeight.w900,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Max Players
                    SizedBox(
                      width: threeWidth,
                      child: Container(
                        decoration: const BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage('assets/png/text.png'),
                            fit: BoxFit.fill,
                          ),
                        ),
                        child: TextField(
                          controller: maxPlayersController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Players',
                            hintStyle: TextStyle(
                              color: Colors.black54,
                              fontWeight: FontWeight.w900,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Search button bằng asset
                    InkWell(
                      onTap: _loadRooms,
                      onHighlightChanged: (isPressed) {
                        setState(() {
                          _scale = isPressed ? 0.8 : 1.0;
                        });
                      },
                      child: AnimatedScale(
                        scale: _scale,
                        duration: Duration(milliseconds: 50),
                        child: Image.asset(
                          "assets/png/ok.png",
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Image.asset(
                  "assets/png/modegame.png",
                  width: sixWidth,
                  fit: BoxFit.fill,
                ),
                const SizedBox(height: 16),
                if (loading) const Center(child: CircularProgressIndicator()),
                if (!loading && rooms.isEmpty)
                  const Text(
                    'Không có phòng nào',
                    style: TextStyle(color: Colors.white),
                  ),
                if (!loading)
                  SizedBox(
                    height: sixHeight,
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: rooms.length,
                      itemBuilder: (context, index) {
                        final room = rooms[index];
                        final bool isPressed = _pressedIndex == index;

                        return GestureDetector(
                          onTapDown: (_) {
                            setState(() => _pressedIndex = index);
                          },
                          onTapUp: (_) {
                            setState(() => _pressedIndex = null);
                            _onRoomSelected(room);
                          },
                          onTapCancel: () {
                            setState(() => _pressedIndex = null);
                          },
                          child: AnimatedScale(
                            scale: isPressed ? 0.9 : 1.0,
                            duration: const Duration(milliseconds: 100),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              width: modeWidth,
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                  image: AssetImage(
                                    "assets/png/container-mode.png",
                                  ),
                                  fit: BoxFit.fill,
                                ),
                              ),
                              padding: const EdgeInsets.all(30.0),
                              child: Row(
                                children: [
                                  const SizedBox(width: 50),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Mode: ${room.difficulty}",
                                        style: const TextStyle(
                                          color: Colors.black,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        "MaxPlayers: ${room.maxPlayers}",
                                        style: const TextStyle(
                                          color: Colors.black,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        "Map: ${room.mapSize}",
                                        style: const TextStyle(
                                          color: Colors.black,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                const SizedBox(height: 190),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
