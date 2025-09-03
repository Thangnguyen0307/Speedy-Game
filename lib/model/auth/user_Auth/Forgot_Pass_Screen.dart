import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:testdemo/app/ads/FooterAdManager.dart';
import 'package:testdemo/app/theme.dart';
import 'package:testdemo/model/auth/service/Auth_Service.dart';
import 'package:testdemo/model/auth/state/Sound_Provider.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  bool _isLoading = false;
  double _forgotScale = 1.0;
  double _leadingScale = 1.0;
  double _actionScale = 1.0;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      AppTheme.showAppDialog(
        context,
        title: "FAIL",
        message: "Please enter your email",
      );
      return;
    }

    setState(() => _isLoading = true);
    final success = await AuthService().forgotPassword(email);
    setState(() => _isLoading = false);

    if (success) {
      if (!mounted) return;
      context.push('/reset-password-otp', extra: email);
    } else {
      if (!mounted) return;
      AppTheme.showAppDialog(
        context,
        title: "FAIL",
        message: "Unable to send OTP. Please try again.",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    double buttonWidth = screenWidth * 0.4;
    if (buttonWidth > 250) {
      buttonWidth = 250;
    }
    double textWidth = screenWidth * 0.9;
    if (textWidth > 450) {
      textWidth = 450;
    }
    double buttonHeight = screenHeight * 0.05;
    if (buttonHeight > 1300) {
      buttonHeight = 1300;
    }
    double containerWidth = screenWidth * 0.97;
    if (containerWidth > 550) {
      containerWidth = 550;
    }
    double containerHeight = screenHeight * 0.6;
    if (containerHeight > 1300) {
      containerHeight = 1300;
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
              minWidth: MediaQuery.of(context).size.width,
              minHeight: MediaQuery.of(context).size.height,
            ),

            child: Center(
              child: Container(
                height: containerHeight,
                width: containerWidth,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/png/container.png'),
                    fit: BoxFit.fill,
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 100,
                  horizontal: 10,
                ),
                child: Column(
                  children: [
                    const Text(
                      'Forgot Password',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Enter your email to receive an OTP for account recovery',
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: textWidth,
                      decoration: const BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage('assets/png/text.png'),
                          fit: BoxFit.fill,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 26),
                      alignment: Alignment.centerLeft,
                      child: TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Email',
                          hintStyle: TextStyle(
                            color: Colors.black54,
                            fontWeight: FontWeight.w900,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 13),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // GradientButton(
                    //   text: 'Gửi OTP',
                    //   onPressed: _isLoading ? null : _submit,
                    //   gradient: grad,
                    //   loading: _isLoading,
                    //   height: 52,
                    // ),
                    GestureDetector(
                      onTap: () {
                        if (!_isLoading) {
                          _submit();
                        }
                      },
                      onTapDown: (_) => setState(() => _forgotScale = 0.9),
                      onTapUp: (_) => setState(() => _forgotScale = 1.0),
                      onTapCancel: () => setState(() => _forgotScale = 1.0),
                      child: AnimatedScale(
                        scale: _forgotScale,
                        duration: const Duration(milliseconds: 100),
                        child: Container(
                          height: buttonHeight,
                          width: buttonWidth,
                          decoration: const BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage('assets/png/button.png'),
                              fit: BoxFit.fill,
                            ),
                          ),
                          alignment: Alignment.center,
                          child:
                              _isLoading
                                  ? const CircularProgressIndicator()
                                  : const Text(
                                    'Send OTP',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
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
