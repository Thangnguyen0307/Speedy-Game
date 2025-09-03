import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testdemo/app/ads/AppOpenAdManager.dart';
import 'package:testdemo/app/ads/FooterAdManager.dart';
import 'package:testdemo/app/theme.dart';
import 'package:testdemo/model/auth/service/Auth_Service.dart';
import 'package:testdemo/model/auth/service/Socket_Service.dart';
import 'package:testdemo/model/auth/state/Sound_Provider.dart';
import 'package:testdemo/model/auth/state/User_Provider.dart';
import 'package:testdemo/share/type/model/Auth_Response_Model.dart';

class BannerApp extends StatefulWidget {
  const BannerApp({super.key});

  @override
  State<BannerApp> createState() => _BannerAppState();
}

class _BannerAppState extends State<BannerApp> with WidgetsBindingObserver {
  bool _isLoading = true;
  final SocketService _socketService = SocketService();
  bool _isSocketConnected = false;
  double _actionScale = 1.0;
  double _registerScale = 1.0;
  double _loginScale = 1.0;
  double _switchScale = 1.0;
  double _startScale = 1.0;

  // final url = 'https://speedycount-staging.amazingtech.cc';
  final url = 'https://speedycount-prod.amazingtech.cc';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _logout(BuildContext context) async {
    final confirm = await AppTheme.boolDialog(
      context,
      title: "Confirm",
      message: "Are you sure you want to log out?",
      buttons: [
        DialogButton(
          text: "Cancel",
          onPressed: () => Navigator.pop(context, false),
        ),
        DialogButton(
          text: "Log Out",
          isPrimary: true,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );

    if (confirm != true) return; // Nếu bấm Hủy thì thoát luôn

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final refreshToken = userProvider.refreshToken;
    final accessToken = userProvider.accessToken;

    if (refreshToken != null && accessToken != null) {
      final success = await AuthService().logout(
        refreshToken: refreshToken,
        accessToken: accessToken,
      );

      if (success) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('user');
        userProvider.clearAuthData();
        if (context.mounted) {
          context.push('/login');
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Log Out Failed')));
        }
      }
    }
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString('user');

    if (userString != null) {
      try {
        final userMap = json.decode(userString);
        final tempUser = AuthResponseModel.fromJson(userMap);

        if (mounted) {
          context.read<UserProvider>().setAuthData(
            accessToken: tempUser.accessToken,
            refreshToken: tempUser.refreshToken,
            user: tempUser.profile,
          );
        }
      } catch (e) {
        debugPrint("Lỗi đọc user: $e");
        await prefs.remove('user');
      }
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<bool> _onWillPop() async {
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
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return _buildBannerUI(context);
  }

  Widget _buildBannerUI(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final name = userProvider.user?.username ?? "Người chơi bí ẩn";
    final isLoggedIn = userProvider.isLoggedIn;
    final soundProvider = Provider.of<SoundProvider>(context, listen: false);
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    double buttonWidth = screenWidth * 0.4;
    if (buttonWidth > 250) {
      buttonWidth = 250;
    }
    double buttonHeight = screenHeight * 0.05;
    if (buttonHeight > 1300) {
      buttonHeight = 1300;
    }

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          foregroundColor: Colors.black,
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
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
        ),
        body: Stack(
          children: [
            /// background
            Positioned.fill(
              child: Image.asset("assets/png/banner.png", fit: BoxFit.cover),
            ),

            SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    /// logo
                    SizedBox(
                      width: buttonWidth,
                      height: buttonWidth,
                      child: Image.asset("assets/image/LogoAppCut.png"),
                    ),
                    const SizedBox(height: 15),

                    if (isLoggedIn) ...[
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: Colors.white.withOpacity(0.2),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "Welcome back, $name!",
                          style: const TextStyle(
                            color: Color.fromARGB(255, 69, 40, 0),
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      /// Nút vào game
                      GestureDetector(
                        onTap:
                            _isSocketConnected || _isLoading
                                ? null
                                : () {
                                  final token =
                                      context.read<UserProvider>().accessToken;
                                  if (token == null || token.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Token không hợp lệ'),
                                      ),
                                    );
                                    return;
                                  }
                                  setState(() => _isLoading = true);
                                  _socketService.connect(
                                    serverUrl: url,
                                    token: token,
                                  );
                                  _socketService.onEvent = (event, data) {
                                    if (!mounted) return;
                                    if (event == 'connect') {
                                      setState(() {
                                        _isSocketConnected = true;
                                        _isLoading = false;
                                      });
                                      context.go('/home');
                                    }
                                  };
                                },
                        onTapDown: (_) => setState(() => _startScale = 0.9),
                        onTapUp: (_) => setState(() => _startScale = 1.0),
                        onTapCancel: () => setState(() => _startScale = 1.0),
                        child: AnimatedScale(
                          scale: _startScale,
                          duration: const Duration(milliseconds: 100),
                          child: Container(
                            height: buttonHeight,
                            width: buttonWidth,
                            decoration: const BoxDecoration(
                              image: DecorationImage(
                                image: AssetImage("assets/png/button.png"),
                                fit: BoxFit.fill,
                              ),
                            ),
                            alignment: Alignment.center,
                            child:
                                _isLoading
                                    ? const CircularProgressIndicator()
                                    : const Text(
                                      "Start Game",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.black,
                                      ),
                                    ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      /// nút đổi tài khoản
                      GestureDetector(
                        onTap: () => _logout(context),
                        onTapDown: (_) {
                          soundProvider.playClick();
                          setState(() => _switchScale = 0.9);
                        },
                        onTapUp:
                            (_) => setState(
                              () => _switchScale = 1.0,
                            ), // khi nhả ra
                        onTapCancel:
                            () => setState(() => _switchScale = 1.0), // nếu hủy
                        child: AnimatedScale(
                          scale: _switchScale,
                          duration: const Duration(milliseconds: 100),
                          child: Container(
                            height: buttonHeight,
                            width: buttonWidth,
                            decoration: const BoxDecoration(
                              image: DecorationImage(
                                image: AssetImage("assets/png/button.png"),
                                fit: BoxFit.fill,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              "Switch Account",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ] else ...[
                      /// nút login
                      GestureDetector(
                        onTap: () => context.push('/login'),
                        onTapDown:
                            (_) => setState(
                              () => _loginScale = 0.9,
                            ), // khi bấm xuống
                        onTapUp:
                            (_) =>
                                setState(() => _loginScale = 1.0), // khi nhả ra
                        onTapCancel:
                            () => setState(() => _loginScale = 1.0), // nếu hủy
                        child: AnimatedScale(
                          scale: _loginScale,
                          duration: const Duration(milliseconds: 100),
                          child: Container(
                            height: buttonHeight,
                            width: buttonWidth,
                            decoration: const BoxDecoration(
                              image: DecorationImage(
                                image: AssetImage("assets/png/button.png"),
                                fit: BoxFit.fill,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              "Login",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      /// nút register
                      GestureDetector(
                        onTap: () => context.push('/register'),
                        onTapDown:
                            (_) => setState(
                              () => _registerScale = 0.9,
                            ), // khi bấm xuống
                        onTapUp:
                            (_) => setState(
                              () => _registerScale = 1.0,
                            ), // khi nhả ra
                        onTapCancel:
                            () =>
                                setState(() => _registerScale = 1.0), // nếu hủy
                        child: AnimatedScale(
                          scale: _registerScale,
                          duration: const Duration(milliseconds: 100),
                          child: Container(
                            height: buttonHeight,
                            width: buttonWidth,
                            decoration: const BoxDecoration(
                              image: DecorationImage(
                                image: AssetImage("assets/png/button.png"),
                                fit: BoxFit.fill,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              "Register",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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
