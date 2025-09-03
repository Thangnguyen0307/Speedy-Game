import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:testdemo/app/ads/FooterAdManager.dart';
import 'package:testdemo/app/theme.dart';
import 'package:testdemo/model/auth/service/Socket_Service.dart';
import 'package:testdemo/model/auth/state/Sound_Provider.dart';

class LobbyListScreen extends StatefulWidget {
  const LobbyListScreen({super.key});

  @override
  State<LobbyListScreen> createState() => _LobbyListScreenState();
}

class _LobbyListScreenState extends State<LobbyListScreen> {
  bool loading = false;
  List<Map<String, dynamic>> lobbies = [];
  bool hasPushedStartGame = false;
  Map<String, dynamic>? latestLobby;
  double _leadingScale = 1.0;
  double _actionScale = 1.0;
  int? _pressedIndex;

  @override
  void initState() {
    super.initState();
    _fetchLobbies();
  }

  bool _toBool(dynamic v) {
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) {
      final s = v.trim().toLowerCase();
      return s == 'true' || s == '1' || s == 'yes';
    }
    return false;
  }

  void _fetchLobbies() {
    setState(() => loading = true);

    SocketService().lobbyList(
      roomCode: '',
      callback: (res) {
        if (!mounted) return;
        setState(() => loading = false);

        if (res != null && res['ok'] == true) {
          final data = (res['lobbies'] as List?) ?? [];
          setState(() {
            lobbies = data.map((e) => Map<String, dynamic>.from(e)).toList();
          });
        } else {
          final errMsg = res?['error'] ?? 'Failed to load lobbies';
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(errMsg)));
        }
      },
    );
  }

  void _joinLobby(String lobbyId, bool needsPassword) async {
    String? pass;

    if (needsPassword) {
      await AppTheme.showAppDialog(
        context,
        title: "Enter password",
        content: StatefulBuilder(
          // để bắt onChanged
          builder: (context, setState) {
            return TextField(
              obscureText: true,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => pass = value,
            );
          },
        ),
        buttons: [
          DialogButton(text: "Cancel", onPressed: () => Navigator.pop(context)),
          DialogButton(
            text: "Join",
            isPrimary: true,
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      );

      if (pass == null || pass!.isEmpty) {
        return; // người dùng bấm hủy hoặc không nhập gì
      }
    }

    final lobby = lobbies.firstWhere(
      (l) => l['lobbyId']?.toString() == lobbyId,
      orElse: () => {},
    );
    final mapSize = (lobby['roomSnapshot']?['mapSize'] ?? '-').toString();
    SocketService().lobbyJoin(
      lobbyId: lobbyId,
      pass: pass,
      callback: (res) {
        try {
          debugPrint('Joined lobby: $res');
          if (res['ok'] == false && res['error'] == 'WRONG_LOBBY_PASS') {
            if (context.mounted) {
              // Cách 1: show dialog
              AppTheme.showAppDialog(
                context,
                title: "Join failed",
                message: "Wrong password. Please try again.",
                buttons: [
                  DialogButton(
                    text: "OK",
                    isPrimary: true,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              );
            }
            return;
          }

          // Lấy totalRounds từ response lobby_join
          final totalRounds = (res['lobby']?['totalRounds'] ?? 1) as int;

          if (!hasPushedStartGame && context.mounted) {
            hasPushedStartGame = true;
            context.push(
              '/start-game',
              extra: {
                'lobbyId': lobbyId,
                'initialLobby': res['lobby'],
                'mapSize': mapSize,
                'totalRounds': totalRounds,
              },
            );
          }
        } catch (e, st) {
          debugPrint('Error in lobbyJoin callback: $e\n$st');
        }
      },
    );

    SocketService().onEvent = (event, data) {
      if (event == 'lobby_update' && data is Map) {
        latestLobby = Map<String, dynamic>.from(data);
      }
    };
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    double sixHeight = screenHeight * 0.6;
    if (sixHeight > 1300) {
      sixHeight = 1300;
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
            child: Image.asset('assets/png/banner.png', fit: BoxFit.cover),
          ),

          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 120),
              child: Image.asset(
                'assets/game/game-final-2.png',
                fit: BoxFit.fill,
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/png/container.png'),
                    fit: BoxFit.fill,
                  ),
                ),
                constraints: BoxConstraints(maxHeight: sixHeight),
                padding: const EdgeInsets.all(16),
                child:
                    loading
                        ? const Center(child: CircularProgressIndicator())
                        : lobbies.isEmpty
                        ? const Center(
                          child: Text(
                            'Chill, bro… no lobby here yet!',
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                        : Container(
                          margin: const EdgeInsets.only(top: 50, bottom: 60),
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(20),
                            itemCount: lobbies.length,
                            separatorBuilder:
                                (_, __) => const SizedBox(height: 16),
                            itemBuilder: (context, index) {
                              final lobby = lobbies[index];
                              final lobbyId =
                                  lobby['lobbyId']?.toString() ?? 'N/A';
                              final ready = (lobby['readyCount'] ?? 0) as int;
                              final mapSize =
                                  (lobby['roomSnapshot']?['mapSize'] ?? '-')
                                      .toString();
                              final mode =
                                  (lobby['roomSnapshot']?['difficulty'] ?? '-')
                                      .toString();
                              final target =
                                  (lobby['targetPlayers'] ?? 0) as int;
                              final progress =
                                  (target > 0)
                                      ? (ready / target).clamp(0.0, 1.0)
                                      : 0.0;
                              final bool isPressed = _pressedIndex == index;
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Column(
                                        children: [
                                          Text(
                                            '#$lobbyId',
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w900,
                                              color: Colors.black,
                                            ),
                                          ),
                                          Text(
                                            'Map: $mapSize | Mode: $mode',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w900,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Spacer(),
                                      GestureDetector(
                                        onTapDown: (_) {
                                          setState(() => _pressedIndex = index);
                                        },
                                        onTapUp: (_) {
                                          setState(() => _pressedIndex = null);
                                          _joinLobby(
                                            lobbyId,
                                            _toBool(lobby['isPass']),
                                          );
                                        },
                                        onTapCancel: () {
                                          setState(() => _pressedIndex = null);
                                        },
                                        child: AnimatedScale(
                                          scale: isPressed ? 0.8 : 1.0,
                                          duration: const Duration(
                                            milliseconds: 50,
                                          ),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 10,
                                              horizontal: 30,
                                            ),
                                            decoration: const BoxDecoration(
                                              image: DecorationImage(
                                                image: AssetImage(
                                                  'assets/png/button.png',
                                                ),
                                                fit: BoxFit.fill,
                                              ),
                                            ),
                                            child: const Text(
                                              'Join',
                                              style: TextStyle(
                                                fontSize: 16,
                                                color: Colors.black,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 4),
                                  Text(
                                    '$ready / $target players',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LinearProgressIndicator(
                                      value: progress,
                                      minHeight: 8,
                                      backgroundColor: Colors.black12,
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                            Colors.purple,
                                          ),
                                    ),
                                  ),

                                  const Divider(
                                    thickness: 1,
                                    color: Colors.black26,
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: const FooterAdManager(),
          ),
        ],
      ),
    );
  }
}
