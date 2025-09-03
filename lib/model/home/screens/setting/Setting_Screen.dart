import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:testdemo/app/ads/FooterAdManager.dart';
import 'package:testdemo/app/theme.dart';
import 'package:testdemo/model/auth/service/Auth_Service.dart';
import 'package:testdemo/model/auth/service/Socket_Service.dart';
import 'package:testdemo/model/auth/state/Sound_Provider.dart';
import 'package:testdemo/model/auth/state/User_Provider.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  _SettingScreenState createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  double _leadingScale = 1.0;
  double _actionScale = 1.0;

  Future<void> _logout(BuildContext context) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final refreshToken = userProvider.refreshToken;
    final accessToken = userProvider.accessToken;
    SocketService().disconnect();
    if (refreshToken != null && accessToken != null) {
      final success = await AuthService().logout(
        refreshToken: refreshToken,
        accessToken: accessToken,
      );
      if (success) {
        userProvider.clearAuthData();
        if (context.mounted) context.go('/login');
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Đăng xuất thất bại')));
        }
      }
    }
  }

  void _confirmLogout(BuildContext context) {
    AppTheme.showAppDialog(
      context,
      title: "Are you sure you want to leave?",
      message: "",
      buttons: [
        DialogButton(
          text: "I won't leave you",
          onPressed: () => Navigator.of(context).pop(),
        ),
        DialogButton(
          text: "I'll be back",
          isPrimary: true,
          onPressed: () {
            Navigator.of(context).pop();
            _logout(context);
          },
        ),
      ],
      stackButtonsVertically: false,
    );
  }

  void _confirmDeleteAccount(BuildContext context) {
    final passwordController = TextEditingController();

    AppTheme.showAppDialog(
      context,
      title: "Confirm Account Deletion",
      content: TextField(
        controller: passwordController,
        obscureText: true,
        decoration: const InputDecoration(labelText: "Enter your password"),
      ),
      buttons: [
        DialogButton(
          text: "Cancel",
          onPressed: () => Navigator.of(context).pop(),
        ),
        DialogButton(
          text: "Delete",
          isPrimary: true,
          onPressed: () async {
            final password = passwordController.text.trim();
            if (password.isEmpty) return;

            Navigator.of(context).pop();

            final userProvider = context.read<UserProvider>();
            final token = userProvider.accessToken;

            if (token != null) {
              final success = await AuthService.deleteAccount(
                token: token,
                password: password,
              );

              if (success) {
                SocketService().disconnect();
                userProvider.clearAuthData();
                if (context.mounted) context.go("/login");
              } else {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Delete account failed")),
                  );
                }
              }
            }
          },
        ),
      ],
      stackButtonsVertically: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    double bgWidth = screenWidth * 0.95;
    if (bgWidth > 550) {
      bgWidth = 550;
    }
    double logoWidth = screenWidth * 0.4;
    if (logoWidth > 350) {
      logoWidth = 350;
    }
    double logoHeight = screenHeight * 0.06;
    if (logoHeight > 300) {
      logoHeight = 300;
    }
    double nightHeight = screenHeight * 0.9;
    if (nightHeight > 1800) {
      nightHeight = 1800;
    }
    double eightHeight = screenHeight * 0.67;
    if (eightHeight > 1400) {
      eightHeight = 1400;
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
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: double.infinity,
              maxHeight: double.infinity,
            ),
            child: Center(
              child: Column(
                children: [
                  const SizedBox(height: 100),
                  Container(
                    width: logoWidth,
                    height: logoHeight,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage("assets/png/setting-logo.png"),
                        fit: BoxFit.fill,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Container(
                    width: bgWidth,
                    height: eightHeight,
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage("assets/png/drawer.png"),
                        fit: BoxFit.fill,
                      ),
                    ),
                    child: SafeArea(
                      child: Column(
                        children: [
                          // Header
                          ClipRRect(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 26,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                border: Border(
                                  bottom: BorderSide(
                                    color: Colors.white.withOpacity(0.2),
                                    width: 0.5,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 28,
                                    backgroundImage:
                                        (user?.avatar != null &&
                                                user!.avatar.isNotEmpty)
                                            ? NetworkImage(
                                              AuthService().getFullAvatarUrl(
                                                user.avatar,
                                              ),
                                            )
                                            : const AssetImage(
                                                  'assets/image1.jpg',
                                                )
                                                as ImageProvider,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          user?.username ?? 'Không rõ',
                                          style: const TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          user?.email ?? '',
                                          style: const TextStyle(
                                            color: Colors.black54,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          // Menu items
                          Expanded(
                            child: ListView(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              children: [
                                _MenuItem(
                                  icon: Icons.person,
                                  text: 'My Profile',
                                  onTap: () => context.push('/profile'),
                                ),
                                const SizedBox(height: 15),
                                _MenuItem(
                                  icon: Icons.lock,
                                  text: 'Change Password',
                                  onTap: () => context.push('/change-password'),
                                ),
                                const SizedBox(height: 15),
                                _MenuItem(
                                  icon: Icons.history,
                                  text: 'History Check-in',
                                  onTap: () => context.push("/history-checkin"),
                                ),
                                const SizedBox(height: 15),
                                _MenuItem(
                                  icon: Icons.history_edu,
                                  text: 'History Game',
                                  onTap: () => context.push("/history-game"),
                                ),
                                const SizedBox(height: 15),
                                _MenuItem(
                                  icon: Icons.delete_forever,
                                  text: 'Delete Account',
                                  onTap: () => _confirmDeleteAccount(context),
                                  isDanger: true,
                                ),
                                const SizedBox(height: 15),
                                _MenuItem(
                                  icon: Icons.logout,
                                  text: 'Logout',
                                  onTap: () => _confirmLogout(context),
                                  isDanger: true,
                                ),
                              ],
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

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final bool isDanger;

  const _MenuItem({
    required this.icon,
    required this.text,
    required this.onTap,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    final isPressed = ValueNotifier(false);
    double screenWidth = MediaQuery.of(context).size.width;
    double buttonWidth = screenWidth * 0.6;
    if (buttonWidth > 350) {
      buttonWidth = 350;
    }

    return ValueListenableBuilder<bool>(
      valueListenable: isPressed,
      builder: (context, pressed, _) {
        return AnimatedScale(
          scale: pressed ? 0.9 : 1.0,
          duration: const Duration(milliseconds: 50),
          curve: Curves.easeOut,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              onHighlightChanged: (value) => isPressed.value = value,
              borderRadius: BorderRadius.circular(12),
              splashColor: Colors.transparent,
              child: Container(
                width: buttonWidth,
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: const DecorationImage(
                    image: AssetImage("assets/png/button-drawer.png"),
                    fit: BoxFit.fill,
                  ),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 8),
                    Icon(
                      icon,
                      size: 20,
                      color:
                          isDanger
                              ? const Color.fromARGB(255, 140, 11, 2)
                              : Colors.black,
                    ),
                    const SizedBox(width: 14),
                    Text(
                      text,
                      style: TextStyle(
                        color:
                            isDanger
                                ? const Color.fromARGB(255, 140, 11, 2)
                                : Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
