import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:testdemo/model/auth/service/Socket_Service.dart';
import 'package:testdemo/model/auth/state/Sound_Provider.dart';

class LobbyCreateScreen extends StatefulWidget {
  final String jwtToken;
  final String roomCode;

  const LobbyCreateScreen({
    super.key,
    required this.jwtToken,
    required this.roomCode,
  });

  @override
  State<LobbyCreateScreen> createState() => _LobbyCreateScreenState();
}

class _LobbyCreateScreenState extends State<LobbyCreateScreen> {
  final passController = TextEditingController();
  final numPlayerController = TextEditingController();
  final totalRoundsController = TextEditingController();

  bool loading = false;
  double _leadingScale = 1.0;
  double _actionScale = 1.0;
  double _scale = 1.0;

  @override
  void dispose() {
    passController.dispose();
    numPlayerController.dispose();
    totalRoundsController.dispose();
    super.dispose();
  }

  void _createLobby() {
    final roomCode = widget.roomCode.trim();
    final pass = passController.text.trim();
    final numPlayer = int.tryParse(numPlayerController.text) ?? 2;
    final totalRounds = int.tryParse(totalRoundsController.text) ?? 5;

    if (roomCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('roomCode không được trống')),
      );
      return;
    }
    if (numPlayer < 1) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Số người chơi phải >= 1')));
      return;
    }

    if (totalRounds < 1) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Số vòng phải >= 1')));
      return;
    }

    setState(() => loading = true);

    SocketService().lobbyCreate(
      roomCode: roomCode,
      targetPlayers: numPlayer,
      totalRounds: totalRounds,
      pass: pass.isEmpty ? null : pass,
      callback: (res) {
        setState(() => loading = false);
        if (res != null && res['ok'] == true) {
          final lobby = res['lobby'];
          context.push(
            '/start-game',
            extra: {
              'lobbyId': lobby['lobbyId'],
              'mapSize': lobby['roomSnapshot']?['mapSize'],
              'initialLobby': {
                'readyCount': lobby['readyCount'],
                'targetPlayers': lobby['targetPlayers'],
                'players': lobby['players'],
                'totalRounds': lobby['totalRounds'],
                'difficulty': lobby['roomSnapshot']?['difficulty'],
                'colorCount': lobby['roomSnapshot']?['colorCount'],
                'shapeCount': lobby['roomSnapshot']?['shapeCount'],
              },
            },
          );
        } else {
          final errMsg =
              (res != null && res['error'] != null)
                  ? res['error']
                  : 'Lỗi không xác định';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Tạo lobby thất bại: $errMsg')),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double fourWidth = screenWidth * 0.4;
    if (fourWidth > 250) {
      fourWidth = 250;
    }
    double sixWidth = screenWidth * 0.6;
    if (sixWidth > 300) {
      sixWidth = 300;
    }
    double nightWidth = screenWidth * 0.9;
    if (nightWidth > 400) {
      nightWidth = 400;
    }
    return Scaffold(
      body: Stack(
        children: [
          // Background phủ toàn màn hình
          Positioned.fill(
            child: Image.asset("assets/png/banner.png", fit: BoxFit.cover),
          ),

          // Nội dung
          SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SizedBox(height: 50),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      InkWell(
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
                            child: Image.asset(
                              'assets/png/back.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                      Spacer(),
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
                              setState(
                                () => _actionScale = isPressed ? 0.8 : 1.0,
                              );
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
                  const SizedBox(height: 130),
                  Image.asset(
                    "assets/png/newgame.png",
                    width: sixWidth,
                    fit: BoxFit.fill,
                  ),
                  const SizedBox(height: 10),
                  // Ô nhập pass
                  Container(
                    width: nightWidth,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 8,
                    ),
                    padding: EdgeInsets.only(top: 10, bottom: 10),

                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage("assets/png/text.png"),
                        fit: BoxFit.fill,
                      ),
                    ),
                    child: TextField(
                      controller: passController,
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: "Password (option)",
                        hintStyle: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 34),
                      ),
                      obscureText: true,
                    ),
                  ),

                  // Ô nhập số người chơi
                  Container(
                    width: nightWidth,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 8,
                    ),
                    padding: EdgeInsets.only(top: 10, bottom: 10),
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage("assets/png/text.png"),
                        fit: BoxFit.fill,
                      ),
                    ),
                    child: TextField(
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                      controller: numPlayerController,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: "Number of Players (default: 2)",
                        hintStyle: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 34),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),

                  // Ô nhập số vòng
                  Container(
                    width: nightWidth,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 8,
                    ),
                    padding: EdgeInsets.only(top: 10, bottom: 10),
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage("assets/png/text.png"),
                        fit: BoxFit.fill,
                      ),
                    ),
                    child: TextField(
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                      controller: totalRoundsController,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: "Number of Rounds (default: 5)",
                        hintStyle: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 34),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Nút tạo lobby
                  InkWell(
                    onTap: loading ? null : _createLobby,
                    onHighlightChanged: (isPressed) {
                      setState(() {
                        _scale = isPressed ? 0.9 : 1.0;
                      });
                    },
                    child: AnimatedScale(
                      scale: _scale,
                      duration: Duration(milliseconds: 100),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Image.asset(
                            "assets/png/button.png",
                            width: fourWidth,
                            fit: BoxFit.fill,
                          ),
                          loading
                              ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                              : const Text(
                                "Create",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
