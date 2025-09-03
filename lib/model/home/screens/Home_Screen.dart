import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:testdemo/app/ads/FooterAdManager.dart';
import 'package:testdemo/app/theme.dart';
import 'package:testdemo/model/auth/service/Auth_Service.dart';
import 'package:testdemo/model/auth/service/Game_Room_Service.dart';
import 'package:testdemo/model/auth/service/Socket_Service.dart';
import 'package:testdemo/model/auth/state/Sound_Provider.dart';
import 'package:testdemo/model/auth/state/User_Provider.dart';
import 'package:testdemo/share/type/data/DBHelper.dart';
import 'package:testdemo/share/type/model/LeaderBoard_Model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final lobbyIdController = TextEditingController();
  double _okScale = 1.0;
  double _actionScale = 1.0;
  double _settingScale = 1.0;
  double _leadingScale = 1.0;
  bool _hasLoadedUser = false;
  List<LeaderboardItem> _leaderboard = [];

  @override
  void initState() async {
    super.initState();
    await _loadLeaderboard();
    await _checkAttendance();
  }

  Future<void> _checkAttendance() async {
    final user = context.read<UserProvider>().user;
    final today = DateTime.now();
    final todayStr = "${today.year}-${today.month}-${today.day}";

    final lastCheck = await DBHelper().getLastAttendance(user!.id);

    if (lastCheck == null || lastCheck['checkInDate'] != todayStr) {
      // Chưa điểm danh -> tiến hành điểm danh mới
      await DBHelper().markAttendance(user.id);
      final totalDays = await DBHelper().getAttendanceDays(user.id);

      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          AppTheme.showAppDialog(
            context,
            title: "Check-in successful!",
            message: "You’ve checked in for Day $totalDays.",
            buttonText: "OK",
          );
        });
      }
    }
  }

  Future<void> _loadLocalUser() async {
    final userId = context.watch<UserProvider?>()!.user!.id;
    final localUser = await DBHelper().getUserById(userId);
    print(localUser);
    if (localUser != null) {
      context.read<UserProvider>().setUser(localUser);
    }
    print(localUser);
  }

  Future<void> _loadLeaderboard() async {
    final data = await GameRoomService.getLeaderboardTop(context: context);
    setState(() {
      _leaderboard = data;
    });
    print("Top leaderboard: $_leaderboard");
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasLoadedUser) {
      _hasLoadedUser = true;
      _loadLocalUser();
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    final user = context.watch<UserProvider>().user;

    double oneWidth = screenWidth * 0.12;
    if (oneWidth > 150) {
      oneWidth = 150;
    }
    double oneHeight = screenHeight * 0.1;
    if (oneHeight > 150) {
      oneHeight = 150;
    }
    double rankWidth = screenWidth * 0.9;
    if (rankWidth > 450) {
      rankWidth = 450;
    }
    double rankHeight = screenHeight * 0.6;
    if (rankHeight > 550) {
      rankHeight = 550;
    }
    double topPlayerHeight = screenHeight * 0.4;
    if (topPlayerHeight > 450) {
      topPlayerHeight = 450;
    }
    double topPlayerWidth = screenWidth * 0.8;
    if (topPlayerWidth > 400) {
      topPlayerWidth = 400;
    }
    double textWidth = screenWidth * 0.75;
    if (textWidth > 350) {
      textWidth = 350;
    }
    double textHeight = screenHeight * 0.05;
    if (textHeight > 150) {
      textHeight = 150;
    }

    return WillPopScope(
      onWillPop: () async {
        final shouldExit = await AppTheme.boolDialog(
          context,
          title: "Do you want to exit the app?",
          buttons: [
            DialogButton(
              text: "Cancel",
              onPressed: () => Navigator.pop(context, false),
            ),
            DialogButton(
              text: "OK",
              isPrimary: true,
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        );
        return shouldExit ?? false;
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          foregroundColor: Colors.black,
          leading: InkWell(
            borderRadius: BorderRadius.circular(8),
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            onTap: () {
              context.push("/profile");
            },
            onHighlightChanged: (isPressed) {
              setState(() => _leadingScale = isPressed ? 0.9 : 1.0);
            },
            child: AnimatedScale(
              scale: _leadingScale,
              duration: const Duration(milliseconds: 50),

              child: Transform.translate(
                offset: const Offset(8, 0),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(
                      "assets/png/border-avatar.png",
                      height: oneWidth,
                      width: oneWidth,
                      fit: BoxFit.fill,
                    ),
                    ClipOval(
                      child: Image.network(
                        AuthService().getFullAvatarUrl(user?.avatar ?? ''),
                        width: oneWidth - 12,
                        height: oneWidth - 12,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            "assets/image/LogoApp.jpg",
                            width: oneWidth - 12,
                            height: oneWidth - 12,
                            fit: BoxFit.cover,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          title: InkWell(
            borderRadius: BorderRadius.circular(8),
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            onTap: () {
              context.push("/profile");
            },
            onHighlightChanged: (isPressed) {
              setState(() => _leadingScale = isPressed ? 0.9 : 1.0);
            },
            child: Transform.scale(
              scale: _leadingScale,
              child: Builder(
                builder: (context) {
                  // Tìm user trong leaderboard
                  final leaderboardUser = _leaderboard.firstWhere(
                    (p) => p.userId == user?.id,
                    orElse:
                        () => LeaderboardItem(
                          userId: user?.id ?? '',
                          username: user?.username ?? 'Unknown',
                          avatar: user?.avatar ?? '',
                          totalScore: user?.totalScore ?? 0,
                          rank: -1,
                          level: user!.level,
                        ),
                  );

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        leaderboardUser.username,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                        ),
                      ),
                      if (leaderboardUser.level != -1)
                        Text(
                          "Level: ${leaderboardUser.level}",
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 16,
                            fontWeight: FontWeight.w200,
                          ),
                        ),
                      Text(
                        "Score: ${leaderboardUser.totalScore}",
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                          fontWeight: FontWeight.w200,
                        ),
                      ),
                    ],
                  );
                },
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
            Builder(
              builder: (context) {
                return InkWell(
                  borderRadius: BorderRadius.circular(8),
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  onTap: () {
                    context.push('/setting');
                  },
                  onHighlightChanged: (isPressed) {
                    setState(() => _settingScale = isPressed ? 0.8 : 1.0);
                  },
                  child: AnimatedScale(
                    scale: _settingScale,
                    duration: const Duration(milliseconds: 50),
                    child: Image.asset(
                      'assets/png/setting.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: 10),
          ],
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
        ),

        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset("assets/png/banner.png", fit: BoxFit.cover),
            ),
            Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Stack(
                            alignment: Alignment.centerLeft,
                            children: [
                              Positioned.fill(
                                left: 30,
                                child: Image.asset(
                                  "assets/png/text.png",
                                  fit: BoxFit.fill,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 55),
                                child: TextField(
                                  controller: lobbyIdController,
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    hintText: "Enter Lobby ID",
                                    hintStyle: TextStyle(
                                      color: Colors.black54,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Nút join bằng hình asset
                        GestureDetector(
                          onTapDown: (_) => setState(() => _okScale = 0.8),
                          onTapUp: (_) => setState(() => _okScale = 1.0),
                          onTapCancel: () => setState(() => _okScale = 1.0),
                          onTap: () async {
                            await Future.delayed(
                              const Duration(milliseconds: 80),
                            );
                            final lobbyId = lobbyIdController.text.trim();
                            if (lobbyId.isEmpty) return;

                            Future<void> tryJoin({String? pass}) async {
                              SocketService().lobbyJoin(
                                lobbyId: lobbyId,
                                pass: pass,
                                callback: (res) async {
                                  debugPrint("Join response: $res");

                                  if (res["ok"] == true) {
                                    if (context.mounted) {
                                      context.push(
                                        '/start-game',
                                        extra: {
                                          'lobbyId': lobbyId,
                                          'initialLobby': res['lobby'],
                                          'mapSize':
                                              res['lobby']?['roomSnapshot']?['mapSize'],
                                        },
                                      );
                                    }
                                  } else if (res["ok"] == false &&
                                      res["error"] == "WRONG_LOBBY_PASS") {
                                    final passController =
                                        TextEditingController();
                                    String? enteredPass;
                                    await AppTheme.showAppDialog(
                                      context,
                                      title: "Enter Password",
                                      content: TextField(
                                        controller: passController,
                                        obscureText: true,
                                        decoration: const InputDecoration(
                                          hintText: "Password",
                                          border: OutlineInputBorder(),
                                        ),
                                      ),
                                      buttons: [
                                        DialogButton(
                                          text: "Cancel",
                                          onPressed:
                                              () => Navigator.pop(
                                                context,
                                              ), // không trả về pass
                                        ),
                                        DialogButton(
                                          text: "Join",
                                          isPrimary: true,
                                          onPressed: () {
                                            Navigator.pop(context);
                                            enteredPass =
                                                passController.text.trim();
                                          },
                                        ),
                                      ],
                                      stackButtonsVertically: false,
                                    );
                                    if (enteredPass != null &&
                                        enteredPass!.isNotEmpty) {
                                      await tryJoin(pass: enteredPass);
                                    }
                                  } else {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          backgroundColor: Colors.transparent,
                                          elevation: 0,
                                          content: Container(
                                            decoration: BoxDecoration(
                                              image: DecorationImage(
                                                image: AssetImage(
                                                  "assets/png/text.png",
                                                ),
                                                fit: BoxFit.fill,
                                              ),
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 26,
                                              vertical: 16,
                                            ),
                                            child: Text(
                                              res['error'] ?? 'Join failed',
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                },
                              );
                            }

                            await tryJoin();
                          },
                          child: AnimatedScale(
                            scale: _okScale,
                            duration: const Duration(milliseconds: 50),
                            child: Image.asset(
                              "assets/png/ok.png",
                              fit: BoxFit.fill,
                            ),
                          ),
                        ),
                        const SizedBox(width: 40),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Nút "Tạo sân chơi mới"
                        _MenuButton(
                          text: "NEW GAME",
                          onTap: () => context.push('/select-room'),
                        ),
                        const SizedBox(width: 16),

                        // Nút "Tìm các sân chơi có sẵn
                        _MenuButton(
                          text: "LIST LOBBIES",
                          onTap: () => context.push('/lobby-list'),
                        ),
                      ],
                    ),
                    Container(
                      height: rankHeight,
                      width: rankWidth,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage("assets/png/container.png"),
                        ),
                      ),
                      padding: const EdgeInsets.only(top: 80),
                      child: Container(
                        height: topPlayerHeight,
                        width: topPlayerWidth,
                        child: Column(
                          children: [
                            Container(
                              height: textHeight,
                              width: textWidth,
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                  image: AssetImage("assets/png/text.png"),
                                  fit: BoxFit.fill,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                "Top 20 Players–Total Score",
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                ),
                              ),
                            ),
                            Expanded(
                              child: ListView.separated(
                                padding: EdgeInsets.zero,
                                itemCount: _leaderboard.length,
                                itemBuilder: (context, index) {
                                  final player = _leaderboard[index];

                                  Widget rankWidget;
                                  switch (player.rank) {
                                    case 1:
                                      rankWidget = Image.asset(
                                        "assets/png/top1.png", // ảnh của bạn cho top 1
                                        width: 40,
                                        height: 40,
                                        fit: BoxFit.fill,
                                      );
                                      break;
                                    case 2:
                                      rankWidget = Image.asset(
                                        "assets/png/top2.png", // ảnh của bạn cho top 2
                                        width: 40,
                                        height: 40,
                                        fit: BoxFit.fill,
                                      );
                                      break;
                                    case 3:
                                      rankWidget = Image.asset(
                                        "assets/png/top3.png", // ảnh của bạn cho top 3
                                        width: 40,
                                        height: 40,
                                        fit: BoxFit.fill,
                                      );
                                      break;
                                    default:
                                      rankWidget = Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.3),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          "${player.rank}",
                                          style: const TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      );
                                  }

                                  return Container(
                                    margin: const EdgeInsets.only(
                                      left: 30,
                                      top: 6,
                                    ),
                                    child: Row(
                                      children: [
                                        rankWidget,
                                        const SizedBox(width: 8),
                                        Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            Image.asset(
                                              "assets/png/border-profile.png",
                                              height: oneWidth,
                                              width: oneWidth,
                                              fit: BoxFit.fill,
                                            ),
                                            ClipOval(
                                              child: Image.network(
                                                AuthService().getFullAvatarUrl(
                                                  player.avatar,
                                                ),
                                                width: oneWidth - 10,
                                                height: oneWidth - 10,
                                                fit: BoxFit.cover,
                                                errorBuilder: (
                                                  context,
                                                  error,
                                                  stackTrace,
                                                ) {
                                                  return Image.asset(
                                                    "assets/image/LogoApp.jpg",
                                                    width: oneWidth - 10,
                                                    height: oneWidth - 10,
                                                    fit: BoxFit.cover,
                                                  );
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(width: 8),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "${player.username}",
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                            Text(
                                              "Score: ${player.totalScore}",
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                separatorBuilder:
                                    (context, index) => Divider(
                                      color: Colors.black.withOpacity(0.2),
                                      thickness: 1,
                                      indent: 50,
                                      endIndent: 20,
                                    ),
                              ),
                            ),
                            const SizedBox(height: 80),
                          ],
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
      ),
    );
  }
}

// Nút style giống login (dùng image asset)
class _MenuButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const _MenuButton({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scaleNotifier = ValueNotifier<double>(1.0);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        onTap: onTap,
        onTapDown: (_) => scaleNotifier.value = 0.9,
        onTapUp: (_) => scaleNotifier.value = 1.0,
        onTapCancel: () => scaleNotifier.value = 1.0,
        child: ValueListenableBuilder<double>(
          valueListenable: scaleNotifier,
          builder: (context, scale, child) {
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: scale, end: scale),
              duration: const Duration(milliseconds: 100),
              curve: Curves.easeOut,
              builder: (context, value, child) {
                return Transform.scale(scale: value, child: child);
              },
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Image.asset("assets/png/button.png", fit: BoxFit.fill),
                  Text(
                    text,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      shadows: [
                        Shadow(
                          offset: Offset(1, 2),
                          blurRadius: 4,
                          color: Colors.black54,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
