import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:testdemo/app/ads/FooterAdManager.dart';
import 'package:testdemo/model/auth/service/Auth_Service.dart';
import 'package:testdemo/model/auth/state/Sound_Provider.dart';
import 'package:testdemo/model/auth/state/User_Provider.dart';
import 'package:testdemo/app/theme.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  double _leadingScale = 1.0;
  double _actionScale = 1.0;
  double _buttonScale = 1.0;

  bool _isLoading = false;

  void _changePassword() async {
    final currentPassword = _currentPasswordController.text.trim();
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (currentPassword.isEmpty ||
        newPassword.isEmpty ||
        confirmPassword.isEmpty) {
      AppTheme.showAppDialog(
        context,
        title: "Error",
        message: "Please fill all fields",
      );
      return;
    }

    if (newPassword != confirmPassword) {
      AppTheme.showAppDialog(
        context,
        title: "Error",
        message: "New password does not match",
      );
      return;
    }

    final userProvider = context.read<UserProvider>();
    final token = userProvider.accessToken;
    if (token == null) return;

    setState(() => _isLoading = true);
    final success = await AuthService.changePassword(
      token: token,
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    setState(() => _isLoading = false);

    if (success) {
      AppTheme.showAppDialog(
        context,
        title: "Success",
        message: "Password changed successfully",
        buttons: [
          DialogButton(
            text: "OK",
            isPrimary: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
    } else {
      AppTheme.showAppDialog(
        context,
        title: "Failed",
        message: "Change password failed. Please check your current password.",
        buttons: [
          DialogButton(
            text: "OK",
            isPrimary: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    double nightWidth = screenWidth * 0.9;
    if (nightWidth > 450) {
      nightWidth = 450;
    }
    double fourWidth = screenWidth * 0.4;
    if (fourWidth > 350) {
      fourWidth = 350;
    }
    double logoHeight = screenHeight * 0.05;
    if (logoHeight > 250) {
      logoHeight = 250;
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
            child: Image.asset('assets/png/banner.png', fit: BoxFit.cover),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width,
              minHeight: MediaQuery.of(context).size.height,
            ),
            child: Center(
              child: Container(
                padding: const EdgeInsets.only(
                  left: 20.0,
                  right: 20.0,
                  top: 150.0,
                ),
                child: Column(
                  children: [
                    Container(
                      width: fourWidth,
                      height: logoHeight,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage("assets/png/change-password.png"),
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: nightWidth,
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      decoration: BoxDecoration(
                        image: const DecorationImage(
                          image: AssetImage('assets/png/text.png'),
                          fit: BoxFit.fill,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextField(
                        controller: _currentPasswordController,
                        obscureText: true,
                        style: const TextStyle(color: Colors.black),
                        decoration: const InputDecoration(
                          hintText: "Current Password",
                          border: InputBorder.none,
                          hintStyle: TextStyle(color: Colors.black54),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // New Password
                    Container(
                      decoration: BoxDecoration(
                        image: const DecorationImage(
                          image: AssetImage('assets/png/text.png'),
                          fit: BoxFit.fill,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      width: nightWidth,
                      padding: const EdgeInsets.symmetric(horizontal: 30),

                      child: TextField(
                        controller: _newPasswordController,
                        obscureText: true,
                        style: const TextStyle(color: Colors.black),
                        decoration: const InputDecoration(
                          hintText: "New Password",
                          border: InputBorder.none,
                          hintStyle: TextStyle(color: Colors.black54),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Confirm New Password
                    Container(
                      decoration: BoxDecoration(
                        image: const DecorationImage(
                          image: AssetImage('assets/png/text.png'),
                          fit: BoxFit.fill,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      width: nightWidth,
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: TextField(
                        controller: _confirmPasswordController,
                        obscureText: true,
                        style: const TextStyle(color: Colors.black),
                        decoration: const InputDecoration(
                          hintText: "Confirm New Password",
                          border: InputBorder.none,
                          hintStyle: TextStyle(color: Colors.black54),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    InkWell(
                      onTap: _isLoading ? null : _changePassword,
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
                            _isLoading
                                ? const CircularProgressIndicator(
                                  color: Colors.black54,
                                )
                                : const Text(
                                  "Confirm",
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
