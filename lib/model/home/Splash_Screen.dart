import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testdemo/app/Firebase_Version.dart';
import 'package:testdemo/model/auth/service/Auth_Service.dart';
import 'package:testdemo/model/auth/state/User_Provider.dart';
import 'package:testdemo/share/type/data/DBHelper.dart';
import 'package:testdemo/share/type/model/User_Model.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _loading = true;
  UserModel? _user;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..forward();

    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _loadUser();
    _start();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString('user');

    try {
      final userMap = json.decode(userString!);
      final token = userMap['accessToken'];
      final refreshToken = userMap['refreshToken'];

      debugPrint("==> Checking token: $token refreshToken: $refreshToken");

      try {
        // Gọi thử với accessToken cũ
        final profile = await AuthService().getMe(context, token);

        context.read<UserProvider>().setUser(profile!);

        if (mounted) {
          setState(() {
            _user = profile;
            _loading = false;
          });
        }
      } catch (e) {
        debugPrint("Access token hết hạn, đang thử refresh...");

        if (refreshToken == null) throw Exception("Không có refresh token");

        final newAccessToken = await AuthService().refreshToken(refreshToken);
        if (newAccessToken == null) throw Exception("Refresh thất bại");

        // Dùng accessToken mới để gọi lại getMe
        final profile = await AuthService().getMe(context, newAccessToken);

        context.read<UserProvider>().setUser(profile!);

        await prefs.setString(
          'user',
          jsonEncode({...profile.toJson(), 'refreshToken': refreshToken}),
        );

        if (mounted) {
          setState(() {
            _user = profile;
            _loading = false;
          });
        }
      }
    } catch (e) {
      debugPrint("Load user error: $e");
      await prefs.remove('user');
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _start() async {
    final allowContinue = await checkForceUpdate(context);
    if (!allowContinue) return;
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      context.go('/banner');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: Center(
        child: FadeTransition(
          opacity: _animation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 60,
                backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                backgroundImage: const AssetImage('assets/image/LogoApp.jpg'),
              ),
              const SizedBox(height: 24),
              Text(
                "Đang khởi động ứng dụng...",
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  color: theme.colorScheme.onBackground.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 32),
              const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
