import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:testdemo/app/ads/FooterAdManager.dart';
import 'package:testdemo/app/theme.dart';
import 'package:testdemo/model/auth/service/Auth_Service.dart';
import 'package:testdemo/model/auth/state/Sound_Provider.dart';
import 'package:testdemo/model/auth/state/User_Provider.dart';
import 'package:testdemo/share/type/data/DBHelper.dart';
import 'package:testdemo/share/type/model/User_Model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserModel? _user;
  bool _loading = true;
  double _leadingScale = 1.0;
  double _actionScale = 1.0;
  double _buttonScale = 1.0;
  double _bioScale = 1.0;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    setState(() => _loading = true);

    try {
      final authService = AuthService();
      final token = context.read<UserProvider>().accessToken;
      final user = await authService.getMe(context, token!);

      if (user != null) {
        setState(() {
          _user = user;
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
      }
    } catch (e) {
      print("Error loading user: $e");
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    double nightWidth = screenWidth * 0.95;
    if (nightWidth > 500) {
      nightWidth = 500;
    }
    double fourWidth = screenWidth * 0.35;
    if (fourWidth > 300) {
      fourWidth = 300;
    }
    double sixWidth = screenWidth * 0.6;
    if (sixWidth > 400) {
      sixWidth = 400;
    }
    double textWidth = screenWidth * 0.85;
    if (textWidth > 400) {
      textWidth = 400;
    }
    double headerHeight = screenHeight * 0.065;
    if (headerHeight > 200) {
      headerHeight = 200;
    }
    double textHeight = screenHeight * 0.05;
    if (textHeight > 200) {
      textHeight = 200;
    }
    double sevenHeight = screenHeight * 0.65;
    if (sevenHeight > 1000) {
      sevenHeight = 1000;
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
        title: Container(
          width: sixWidth,
          height: headerHeight,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/png/profile.png"),
              fit: BoxFit.fill,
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
                  soundProvider.toggleMute();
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

          /// nội dung chính
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _user == null
              ? const Center(child: Text("Chưa có thông tin user"))
              : SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height,
                  ),

                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 40),
                        Container(
                          width: nightWidth,
                          height: sevenHeight,
                          decoration: BoxDecoration(
                            image: const DecorationImage(
                              image: AssetImage(
                                'assets/png/container-profile.png',
                              ),
                              fit: BoxFit.fill,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Column(
                            children: [
                              const SizedBox(height: 60),
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  Image.asset(
                                    "assets/png/border-profile.png",
                                    height: fourWidth,
                                    width: fourWidth,
                                    fit: BoxFit.fill,
                                  ),
                                  ClipOval(
                                    child: Image.network(
                                      AuthService().getFullAvatarUrl(
                                        _user?.avatar ?? '',
                                      ),
                                      width: fourWidth - 38,
                                      height: fourWidth - 38,
                                      fit: BoxFit.cover,
                                      errorBuilder: (
                                        context,
                                        error,
                                        stackTrace,
                                      ) {
                                        return Image.asset(
                                          "assets/image/LogoApp.jpg",
                                          width: fourWidth - 38,
                                          height: fourWidth - 38,
                                          fit: BoxFit.cover,
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _user!.username,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                _user!.email,
                                style: const TextStyle(color: Colors.black),
                              ),
                              const SizedBox(height: 20),

                              // 🟢 Level
                              Container(
                                width: textWidth,
                                height: textHeight,
                                margin: const EdgeInsets.only(bottom: 15),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 30,
                                ),
                                decoration: const BoxDecoration(
                                  image: DecorationImage(
                                    image: AssetImage('assets/png/text.png'),
                                    fit: BoxFit.fill,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Text(
                                      "Level: ",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        _user!.level,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // 🟢 Total Score
                              Container(
                                width: textWidth,
                                height: textHeight,
                                margin: const EdgeInsets.only(bottom: 15),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 30,
                                ),
                                decoration: const BoxDecoration(
                                  image: DecorationImage(
                                    image: AssetImage('assets/png/text.png'),
                                    fit: BoxFit.fill,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Text(
                                      "Score: ",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        _user!.totalScore.toString(),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Status
                              Container(
                                width: textWidth,
                                height: textHeight,
                                margin: const EdgeInsets.only(bottom: 15),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 30,
                                ),
                                decoration: const BoxDecoration(
                                  image: DecorationImage(
                                    image: AssetImage('assets/png/text.png'),
                                    fit: BoxFit.fill,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Text(
                                      "Status: ",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        _user!.status,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Bio
                              InkWell(
                                onTap: () {
                                  if (_user!.bio.isNotEmpty) {
                                    AppTheme.showAppDialog(
                                      context,
                                      title: "Bio",
                                      message: _user!.bio,
                                    );
                                  }
                                },
                                onHighlightChanged: (isPressed) {
                                  setState(() {
                                    _bioScale = isPressed ? 0.9 : 1.0;
                                  });
                                },
                                child: AnimatedScale(
                                  scale: _bioScale,
                                  duration: Duration(milliseconds: 100),
                                  child: Container(
                                    width: textWidth,
                                    height: textHeight,
                                    margin: const EdgeInsets.only(bottom: 15),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 30,
                                    ),
                                    decoration: const BoxDecoration(
                                      image: DecorationImage(
                                        image: AssetImage(
                                          'assets/png/text.png',
                                        ),
                                        fit: BoxFit.fill,
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        const Text(
                                          "Bio: ",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            _user!.bio,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        InkWell(
                          onTap: () => context.push('/edit-profile'),
                          onHighlightChanged: (isPressed) {
                            setState(() {
                              _buttonScale = isPressed ? 0.9 : 1.0;
                            });
                          },
                          child: AnimatedScale(
                            scale: _buttonScale,
                            duration: Duration(milliseconds: 100),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Image.asset(
                                  "assets/png/button.png",
                                  width: fourWidth,
                                  fit: BoxFit.fill,
                                ),
                                Text(
                                  "Edit Profile",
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
