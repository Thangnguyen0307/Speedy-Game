import 'dart:async';
import 'dart:ui';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:testdemo/app/ads/EndGameAdManager.dart';
import 'package:testdemo/app/ads/FooterAdManager.dart';
import 'package:testdemo/app/ads/RewardedAdManager.dart';
import 'package:testdemo/app/theme.dart';
import 'package:testdemo/model/auth/service/Auth_Service.dart';
import 'package:testdemo/model/auth/service/Game_Room_Service.dart';
import 'package:testdemo/model/auth/service/Socket_Service.dart';
import 'package:testdemo/model/auth/state/Sound_Provider.dart';
import 'package:testdemo/model/auth/state/User_Provider.dart';
import 'package:testdemo/model/home/widget/MapGame.dart';
import 'package:testdemo/model/home/widget/Question_Widget.dart';
import 'package:testdemo/model/home/widget/SubmitAnswer_Widget.dart';
import 'package:testdemo/share/type/data/DBHelper.dart';

class StartGameScreen extends StatefulWidget {
  final String lobbyId;
  final Map<String, dynamic>? initialLobby;
  final String mapSize;

  const StartGameScreen({
    super.key,
    required this.lobbyId,
    this.initialLobby,
    required this.mapSize,
  });

  @override
  State<StartGameScreen> createState() => _StartGameScreenState();
}

class _StartGameScreenState extends State<StartGameScreen> {
  int readyCount = 0;
  int targetPlayers = 1;
  List<dynamic> players = [];
  String? sessionId;

  bool _isLoadingAd = false;

  int countdown = -1;
  int _currentRound = 0;
  int totalRounds = 3;
  int rounds = 3;

  //dem gio 5p ads
  DateTime? _round1StartTime;
  bool _showBonus = true;
  Timer? _bonusTimer;

  Map<String, dynamic>? questionData;
  Map<String, dynamic>? roundResult;

  double _leaveScale = 1.0;
  double _actionScale = 1.0;
  double _guideScale = 1.0;

  void Function(String, dynamic)? _prevOnEvent;
  late int rows;
  late int cols;

  DateTime? _deadline;
  Timer? _deadlineTimer;
  ValueNotifier<int> remainingSecondsNotifier = ValueNotifier(0);

  bool _submitted = false;
  bool _questionView = false;

  //local
  int? _currentGameId;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    EndGameAdManager().init();

    final parts = widget.mapSize.split('x');
    rows = int.tryParse(parts[0]) ?? 6;
    cols = int.tryParse(parts[1]) ?? 8;

    final init = widget.initialLobby;

    if (init != null) {
      readyCount = init['readyCount'] ?? readyCount;
      targetPlayers = init['targetPlayers'] ?? targetPlayers;
      players =
          (init['players'] is List)
              ? List<dynamic>.from(init['players'])
              : players;
      totalRounds = (init['totalRounds'] ?? rounds).toInt();
      print('✅ Total rounds: $totalRounds');
    }
    SocketService().subscribeSessionCreated((session) {
      print("🎯 Got session_created: ${session['sessionId']}");
      _onSessionCreated(session);
    });
    SocketService().onSessionCreated = (session) {
      print("🎯 Got session_created: ${session['sessionId']}");
      _onSessionCreated(session);
    };
    final lastSession = SocketService().lastSessionCreated;
    if (lastSession != null) {
      print("🎯 Got previous session_created: ${lastSession['sessionId']}");
      _onSessionCreated(lastSession);
    }
    // save previous handler
    _prevOnEvent = SocketService().onEvent;

    // attach unified handler
    SocketService().onEvent = (event, data) {
      _prevOnEvent?.call(event, data);
      switch (event) {
        case 'lobby_update':
          _onLobbyUpdate(data);
          break;
        case 'countdown':
          Provider.of<SoundProvider>(context, listen: false).playCountdown();
          _questionView = false;
          _onCountdown(data);
          break;
        case 'round_started':
          _submitted = false;
          _questionView = true;

          final roundNo = data["roundNo"];
          if (roundNo == 1) {
            setState(() {
              _round1StartTime = DateTime.now();
              _showBonus = true;
            });

            // Cancel timer cũ nếu có
            _bonusTimer?.cancel();

            // Sau 5 phút ẩn nút
            _bonusTimer = Timer(const Duration(minutes: 5), () {
              if (mounted) {
                setState(() {
                  _showBonus = false;
                });
              }
            });
          }

          _onRoundStarted(data);
          break;
        case 'round_finished':
          _onRoundFinished(data);
          break;
        case 'round_progress':
          _onRoundProgress(data);
          break;
        case 'join_lobby':
          _onJoinLobby(data);
          break;
      }
    };
  }

  void _onJoinLobby(dynamic data) {
    debugPrint('[join_lobby] $data');
    if (data is Map && data['ok'] == true) {
      final lobby = data['lobby'] as Map<String, dynamic>?;
      rounds = lobby?['totalRounds'] ?? 3;
    }
  }

  void _onRoundProgress(dynamic data) {
    debugPrint('[round_progress] $data');

    if (data is Map && mounted) {
      // final progress = data['progress'] ?? {};
      // Ví dụ: cập nhật remainingSeconds nếu server gửi
    }
  }

  void _onLobbyUpdate(dynamic data) {
    if (data == null || data['lobbyId'] != widget.lobbyId) return;
    setState(() {
      readyCount = data['readyCount'] ?? readyCount;
      targetPlayers = data['targetPlayers'] ?? targetPlayers;
      players =
          (data['players'] is List)
              ? List<dynamic>.from(data['players'])
              : players;
    });
  }

  void _onSessionCreated(dynamic data) async {
    // if (data == null || data['lobbyId'] != widget.lobbyId) return;
    final user = context.read<UserProvider>().user;
    if (user == null) return;
    _currentUserId = user.id;
    final sid = data['sessionId']?.toString();
    final game = {
      "userId": _currentUserId,
      "sessionId": data["sessionId"], // id từ server
      "name": "Game ${data["sessionId"]}",
      "status": "created",
      "startTime": DateTime.now().toIso8601String(),
      "endTime": null,
    };
    final gameId = await DBHelper().insertGame(game);
    print("✅ Inserted game: localId=$gameId, sessionId=${data["sessionId"]}");
    setState(() {
      _currentGameId = gameId;
      sessionId = sid;
      targetPlayers = data['targetPlayers'] ?? targetPlayers;
      players =
          (data['players'] is List)
              ? List<dynamic>.from(data['players'])
              : players;
      countdown = -1;
    });
    debugPrint("onSessionCreated data: $data");

    // if (sid != null && sid.isNotEmpty) {
    //   SocketService().joinSession(
    //     sessionId: sid,
    //     callback: (res) => debugPrint('joinSession ack: $res'),
    //   );
    // }
  }

  void _onCountdown(dynamic data) {
    if (data == null) return;
    int? seconds;
    final secondsRaw = data['seconds'];
    if (secondsRaw is int)
      seconds = secondsRaw;
    else if (secondsRaw is double)
      seconds = secondsRaw.toInt();
    else if (secondsRaw is String)
      seconds = int.tryParse(secondsRaw);

    if (seconds == null || !mounted) return;
    setState(() => countdown = seconds!);
  }

  void _onRoundStarted(dynamic data) async {
    if (data == null) return;
    final round = {
      "userId": _currentUserId,
      "gameId": _currentGameId, // dùng id local
      "roundNumber": data["roundNo"],
      "startTime": DateTime.now().toIso8601String(),
      "endTime": null,
    };

    final roundId = await DBHelper().insertRound(round);
    print("🎯 Inserted round $roundId for game $_currentGameId");
    final lid = data['lobbyId']?.toString();
    if (lid != null && lid != widget.lobbyId) return;

    final payload =
        (data is Map) ? Map<String, dynamic>.from(data) : {'raw': data};

    // deadline countdown
    final durationMs = payload['durationMs'];
    if (durationMs is int) {
      _deadline = DateTime.now().add(Duration(milliseconds: durationMs));
      _startDeadlineCountdown();
    }

    if (!mounted) return;
    setState(() {
      countdown = 0;
      questionData = payload;
      roundResult = null;
      _currentRound = (payload['roundNo'] ?? 1) - 1;
    });
  }

  void _startDeadlineCountdown() {
    _deadlineTimer?.cancel();
    _deadlineTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_deadline == null) return;
      final diff = _deadline!.difference(DateTime.now()).inSeconds;
      if (diff <= 0) {
        remainingSecondsNotifier.value = 0;
        timer.cancel();
      } else {
        remainingSecondsNotifier.value = diff;
      }
    });
  }

  void _onRoundFinished(dynamic data) async {
    if (data == null) return;
    final db = await DBHelper().db;
    await db.update(
      "rounds",
      {"endTime": DateTime.now().toIso8601String()},
      where: "gameId = ? AND roundNumber = ?",
      whereArgs: [_currentGameId, data["roundNo"]],
    );
    print("🏁 Round ${data["roundNo"]} finished for game $_currentGameId");
    if (!mounted) return;
    setState(() {
      roundResult =
          (data is Map) ? Map<String, dynamic>.from(data) : {'raw': data};
      // questionData = null;
      countdown = -1;
    });
  }

  // ---------- UI Builders ----------
  Widget _buildWaitingView() {
    double screenWidth = MediaQuery.of(context).size.width;
    double fourWidth = screenWidth * 0.4;
    if (fourWidth > 250) {
      fourWidth = 250;
    }

    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/png/container.png"),
          fit: BoxFit.fill,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () {
              Clipboard.setData(ClipboardData(text: widget.lobbyId));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  content: Container(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage("assets/png/text.png"),
                        fit: BoxFit.fill,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 26,
                      vertical: 16,
                    ),
                    child: Text("Copied Lobby ID!"),
                  ),
                ),
              );
            },
            child: Text(
              widget.lobbyId,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                decorationColor: Colors.deepPurple,
                decorationThickness: 3,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Waiting for players',
            style: TextStyle(fontSize: 24, color: Colors.black),
          ),
          const SizedBox(height: 8),
          Text(
            '$readyCount / $targetPlayers players',
            style: const TextStyle(
              fontSize: 24,
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () {
              SocketService().lobbyLeave(
                lobbyId: widget.lobbyId,
                callback: (res) {},
              );
              Navigator.pop(context);
            },
            onHighlightChanged: (isPressed) {
              setState(() {
                _leaveScale = isPressed ? 0.9 : 1.0;
              });
            },
            child: AnimatedScale(
              scale: _leaveScale,
              duration: const Duration(milliseconds: 100),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Image.asset(
                    "assets/png/button.png",
                    width: fourWidth,
                    fit: BoxFit.fill,
                  ),
                  const Text(
                    "Leave Lobby",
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
        ],
      ),
    );
  }

  Widget _buildCountdownView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          countdown > 0 ? '$countdown' : 'Go!',
          style: const TextStyle(fontSize: 96, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  //bộ đếm và roundtotal
  Widget _buildRoundHeader() {
    return ValueListenableBuilder<int>(
      valueListenable: remainingSecondsNotifier,
      builder: (_, value, __) {
        final seconds = value > 0 ? value : 0;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Round ${_currentRound + 1}/$totalRounds',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              '⏳ $seconds seconds',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildGameView() {
    final gameObjects = questionData?['gameObjects'] as List<dynamic>? ?? [];

    return GameWidget(
      game: MapGame(rows: rows, cols: cols, gameObjects: gameObjects),
    );
  }

  Widget _buildRoundResultView() {
    final isLastRound = roundResult?['isLastRound'] == true;
    final winnerUserId = roundResult?['winnerUserId']?.toString();
    final myUserId = Provider.of<UserProvider>(context, listen: false).user!.id;
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    double fourWidth = screenWidth * 0.4;
    if (fourWidth > 250) {
      fourWidth = 250;
    }
    double sixWidth = screenWidth * 0.6;
    if (sixWidth > 400) {
      sixWidth = 400;
    }
    double sevenWidth = screenWidth * 0.75;
    if (sevenWidth > 500) {
      sevenWidth = 500;
    }
    double twoHeight = screenHeight * 0.1;
    if (twoHeight > 350) {
      twoHeight = 350;
    }
    double sixHeight = screenHeight * 0.6;
    if (sixHeight > 1300) {
      sixHeight = 1300;
    }
    double fourHeight = screenHeight * 0.44;
    if (fourHeight > 500) {
      fourHeight = 500;
    }
    double sevenHeight = screenHeight * 0.7;
    if (sevenHeight > 1300) {
      sevenHeight = 1300;
    }

    // --- Round thường ---
    if (!isLastRound) {
      String assetPath;
      if (winnerUserId == null) {
        Provider.of<SoundProvider>(context, listen: false).playLose();
        assetPath = 'assets/image/Lose0_2.png';
      } else if (winnerUserId == myUserId) {
        Provider.of<SoundProvider>(context, listen: false).playWin();
        assetPath = 'assets/image/Win.png';
      } else {
        Provider.of<SoundProvider>(context, listen: false).playLose();
        assetPath = 'assets/image/Lose1_1.png';
      }
      return ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10), // độ mờ
          child: Container(
            height: double.infinity,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25), // lớp màu phủ
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1.5, // viền nhẹ giống kính
              ),
            ),
            child: Center(
              child: Image.asset(
                assetPath,
                width: sevenWidth,
                height: sevenHeight,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      );
    }

    // --- Round cuối (tổng kết) ---
    final standings =
        (roundResult?['standings'] is List)
            ? List<dynamic>.from(roundResult!['standings'])
            : [];

    final finalLeaderboard =
        (roundResult?['finalLeaderboard'] is List)
            ? List<dynamic>.from(roundResult!['finalLeaderboard'])
            : [];

    final leaderboardWithName =
        finalLeaderboard.map((f) {
          final s = standings.firstWhere(
            (e) => e['userId'] == f['userId'],
            orElse: () => {},
          );
          return {
            'userId': f['userId'],
            'totalScore': f['totalScore'],
            'wins': f['wins'],
            'losses': f['losses'],
            'roundsPlayed': f['roundsPlayed'],
            'fullName': s['fullName'] ?? 'Unknown Player',
            'avatar': s['avatar'] ?? 'assets/image/LogoApp.jpg',
          };
        }).toList();

    // Sắp xếp giảm dần theo totalScore
    leaderboardWithName.sort(
      (a, b) => (b['totalScore'] ?? 0).compareTo(a['totalScore'] ?? 0),
    );
    final myStanding = leaderboardWithName.firstWhere(
      (e) => e['userId'] == myUserId,
    );
    final myTotalScore = (myStanding['totalScore'] ?? 0);

    return Stack(
      children: [
        Column(
          children: [
            Container(
              height: twoHeight,
              // width: sixWidth,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/png/finish-gme-top.png"),
                  fit: BoxFit.fill,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Container(
              height: fourHeight,
              // width: sixWidth,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/png/finish-game-container.png"),
                  fit: BoxFit.fill,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: 30, right: 16),
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ...leaderboardWithName.map((s) {
                          final fullName =
                              s['fullName']?.toString() ?? 'Unknown';
                          final totalScore = s['totalScore']?.toString() ?? '0';
                          final wins = s['wins']?.toString() ?? '0';
                          final losses = s['losses']?.toString() ?? '0';

                          final avatar =
                              s['avatar'] ?? 'assets/image/LogoApp.jpg';

                          return ListTile(
                            leading: CircleAvatar(
                              backgroundImage:
                                  avatar != null
                                      ? NetworkImage(
                                        AuthService().getFullAvatarUrl(avatar),
                                      )
                                      : null,
                              child: avatar == null ? Text(fullName[0]) : null,
                            ),
                            title: Text(
                              '$fullName',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.black,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Score: $totalScore',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Wins: $wins • Losses: $losses ',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            InkWell(
              onTap: () async {
                await EndGameAdManager().onGameEnd(() {
                  SocketService().lobbyLeave(
                    lobbyId: widget.lobbyId,
                    callback: (res) {},
                  );
                  AuthService().getMe(
                    context,
                    Provider.of<UserProvider>(
                      context,
                      listen: false,
                    ).accessToken!,
                  );
                  context.go('/home');
                });
              },
              onHighlightChanged: (isPressed) {
                setState(() {
                  _leaveScale = isPressed ? 0.9 : 1.0;
                });
              },
              child: AnimatedScale(
                scale: _leaveScale,
                duration: const Duration(milliseconds: 100),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(
                      "assets/png/button.png",
                      width: fourWidth,
                      fit: BoxFit.fill,
                    ),
                    const Text(
                      "Continue",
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
          ],
        ),
        if (myTotalScore > 0 && _showBonus)
          Positioned(
            top: 3,
            right: 1,
            child: GestureDetector(
              onTap: () {
                if (_isLoadingAd) return;
                setState(() => _isLoadingAd = true);
                RewardedAdManager.loadAd(
                  onLoaded: () {
                    RewardedAdManager.showAd(
                      onRewarded: (amount, type) async {
                        print("User earned reward: $amount $type");

                        final result = await GameRoomService.claimEndBonus(
                          context,
                          sessionId!,
                        );
                        if (result != null) {
                          print("Bonus applied: ${result['applied']}");

                          await AppTheme.showAppDialog(
                            context,
                            title: "Congratulations!",
                            message: "You've earned 2× Score",
                            buttons: [
                              DialogButton(
                                text: "OK",
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  context.go('/home');
                                },
                              ),
                            ],
                          );
                        }
                      },
                      onDismissed: () {
                        print("Ad dismissed");
                        setState(() => _isLoadingAd = false);
                      },
                    );
                  },
                );
              },
              child: ClipRRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10), // độ mờ
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.25), // lớp màu phủ
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 1.5, // viền nhẹ giống kính
                      ),
                      image: const DecorationImage(
                        image: AssetImage("assets/png/bonus.png"),
                        fit: BoxFit.fill,
                      ),
                    ),
                    alignment: Alignment.center,
                    child:
                        _isLoadingAd
                            ? const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            )
                            : null,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    remainingSecondsNotifier.dispose();
    _bonusTimer?.cancel();
    SocketService().onEvent = _prevOnEvent;
    _deadlineTimer?.cancel();
    super.dispose();
  }

  Widget _buildMainContent() {
    if (countdown > 0) {
      return _buildCountdownView();
    }

    return Stack(
      children: [
        // Map luôn tồn tại trong cây widget
        Positioned.fill(child: _buildGameView()),

        if (roundResult != null)
          Positioned.fill(child: _buildRoundResultView()),

        if (questionData == null && roundResult == null)
          Positioned.fill(child: _buildWaitingView()),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset("assets/png/banner.png", fit: BoxFit.cover),
          ),
          // Nội dung chính
          SafeArea(
            child: Center(
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 0),
                    child: Row(
                      children: [
                        const SizedBox(width: 20),
                        SizedBox(
                          height: 40,
                          child: Center(
                            child:
                                questionData != null
                                    ? _buildRoundHeader()
                                    : const SizedBox.shrink(),
                          ),
                        ),
                        const Spacer(),

                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          onTap: () {
                            AppTheme.showAppDialog(
                              context,
                              title: "Game Guide",
                              content: SingleChildScrollView(
                                // để kéo nếu nội dung dài
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Text(
                                      "1. In each game, players can customize the number of rounds (be mindful of setting it too high).",
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "2. Players can choose the number of participants per match (up to the maximum allowed by the game mode).",
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "3. A single-player practice mode is available, allowing players to create a lobby with just one player to improve their skills.",
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "4. The duration of each round depends on the selected difficulty level and map of the game mode.",
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "5. A lobby can only start once the required number of players is reached (e.g., if you create a 4-player lobby, you must wait for 3 more players to join before starting).",
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "6. Once the lobby has enough players, the game will automatically trigger a 3-2-1 countdown and begin.",
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "7. Note: Each game will calculate points per round. Points gained or lost depend on the selected map and difficulty level.",
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "8. The winner of each round is the player who answers correctly the fastest. Only one player can win each round.",
                                    ),
                                  ],
                                ),
                              ),
                              buttonText: "OK",
                            );
                          },
                          onHighlightChanged: (isPressed) {
                            setState(() => _guideScale = isPressed ? 0.8 : 1.0);
                          },
                          child: AnimatedScale(
                            scale: _guideScale,
                            duration: const Duration(milliseconds: 50),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Image.asset(
                                'assets/png/guide.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Consumer<SoundProvider>(
                          builder: (context, soundProvider, _) {
                            return InkWell(
                              borderRadius: BorderRadius.circular(8),
                              splashColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              onTap: () {
                                soundProvider.toggleMute();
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
                                      ? 'assets/png/novolum.png'
                                      : 'assets/png/volum.png',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 10),
                      ],
                    ),
                  ),

                  //question
                  Container(
                    height: 50,
                    width: MediaQuery.of(context).size.width * 0.85,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                      color: Colors.white.withOpacity(0.2),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children:
                            (questionData != null && _questionView == true)
                                ? [
                                  const Text(
                                    'Count this image in the grid!',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  QuestionWidget(
                                    shape:
                                        questionData!['question']?['shape']
                                            ?.toString() ??
                                        'square',
                                    color:
                                        questionData!['question']?['color']
                                            ?.toString() ??
                                        'red',
                                  ),
                                ]
                                : [],
                      ),
                    ),
                  ),

                  // Card content
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.98,
                    height: MediaQuery.of(context).size.height * 0.62,
                    child: Card(
                      color: Colors.transparent,
                      // color: Colors.white,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height * 0.62,
                        child: Padding(
                          padding: const EdgeInsets.all(0),
                          child: _buildMainContent(),
                        ),
                      ),
                    ),
                  ),

                  // SubmitAnswer
                  if (questionData != null)
                    Flexible(
                      fit: FlexFit.loose,
                      flex: 1,
                      child: Center(
                        child:
                            _submitted
                                ? Image.asset(
                                  "assets/png/submit2.png",

                                  fit: BoxFit.fill,
                                )
                                : SubmitAnswerWidget(
                                  questionData: questionData!,
                                  currentRound: _currentRound,
                                  sessionId: sessionId ?? '',
                                  onSubmit: (answer) {
                                    setState(() {
                                      _submitted = true;
                                    });
                                    print(
                                      ">>> Submit pressed, answer=$answer, sessionId=$sessionId, round=${_currentRound + 1}",
                                    );
                                    SocketService().submitAnswer(
                                      sessionId: sessionId!,
                                      roundNo: _currentRound + 1,
                                      answerNumber: answer,
                                      callback:
                                          (res) => debugPrint(
                                            '[submitAnswer] Response: $res',
                                          ),
                                    );
                                  },
                                ),
                      ),
                    ),
                ],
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
