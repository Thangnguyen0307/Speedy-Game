import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testdemo/app/theme.dart';
import 'package:testdemo/model/auth/service/Auth_Service.dart';
import 'package:testdemo/model/auth/service/Socket_Service.dart';
import 'package:testdemo/model/auth/state/User_Provider.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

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
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('user');
        userProvider.clearAuthData();
        if (context.mounted) {
          context.go('/login');
        }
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

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.85,
      backgroundColor: Colors.transparent, // bỏ màu trắng mặc định
      child: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/png/drawer.png"),
            fit: BoxFit.fill,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),
              // Header kính mờ
              ClipRRect(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 24,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.transparent, // overlay nhẹ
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
                            (user?.avatar != null && user!.avatar.isNotEmpty)
                                ? NetworkImage(
                                  AuthService().getFullAvatarUrl(user.avatar),
                                )
                                : const AssetImage('assets/image1.jpg')
                                    as ImageProvider,
                        onBackgroundImageError: (_, __) {
                          Image.asset(
                            "assets/image/LogoApp.jpg",
                            fit: BoxFit.cover,
                          );
                        },
                        child:
                            (user?.avatar == null || user!.avatar.isEmpty)
                                ? null
                                : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                              style: TextStyle(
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
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _DrawerItem(
                      icon: Icons.person,
                      text: 'My Profile',
                      onTap: () => context.push('/profile'),
                    ),
                    const SizedBox(height: 8),
                    _DrawerItem(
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
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final bool isDanger;

  const _DrawerItem({
    required this.icon,
    required this.text,
    required this.onTap,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<bool> isPressed = ValueNotifier(false);

    return ValueListenableBuilder<bool>(
      valueListenable: isPressed,
      builder: (context, pressed, child) {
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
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
                              ? const Color.fromARGB(255, 120, 1, 1)
                              : Colors.black,
                    ),
                    const SizedBox(width: 14),
                    Text(
                      text,
                      style: TextStyle(
                        color:
                            isDanger
                                ? Color.fromARGB(255, 120, 1, 1)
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
