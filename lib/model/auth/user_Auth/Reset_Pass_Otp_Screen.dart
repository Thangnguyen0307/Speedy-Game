import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:testdemo/app/theme.dart'; // AppTheme + GamePalette
import 'package:testdemo/model/auth/service/Auth_Service.dart';
import 'package:testdemo/model/auth/state/Sound_Provider.dart';
import 'package:testdemo/model/home/widget/Common_UI.dart';

class ResetPasswordOtpScreen extends StatefulWidget {
  final String email;
  const ResetPasswordOtpScreen({super.key, required this.email});

  @override
  State<ResetPasswordOtpScreen> createState() => _ResetPasswordOtpScreenState();
}

class _ResetPasswordOtpScreenState extends State<ResetPasswordOtpScreen> {
  final _otpCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isLoading = false;
  bool _obscure = true;
  double _leadingScale = 1.0;
  double _actionScale = 1.0;
  double _submitScale = 1.0;

  @override
  void dispose() {
    _otpCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_otpCtrl.text.trim().isEmpty || _passCtrl.text.trim().isEmpty) {
      await AppTheme.showAppDialog(
        context,
        title: "Thiếu thông tin",
        message: "Vui lòng nhập đầy đủ OTP và mật khẩu mới",
        buttonText: "Đóng",
      );
      return;
    }

    setState(() => _isLoading = true);
    final success = await AuthService().resetPassword(
      widget.email,
      _otpCtrl.text.trim(),
      _passCtrl.text.trim(),
    );
    setState(() => _isLoading = false);

    if (success) {
      if (!mounted) return;
      await AppTheme.showAppDialog(
        context,
        title: "Thành công",
        message: "Mật khẩu đã được đặt lại",
        buttonText: "Đăng nhập",
      );
      if (!mounted) return;
      context.go('/login');
    } else {
      if (!mounted) return;
      await AppTheme.showAppDialog(
        context,
        title: "Thất bại",
        message: "OTP sai hoặc đã hết hạn",
        buttonText: "Thử lại",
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
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const SizedBox(height: 60),
                    Text(
                      "Reset Password",
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.headlineSmall?.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Enter OTP sent to\n${widget.email}",
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.black54,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 20),
                    Container(
                      width: textWidth,
                      margin: const EdgeInsets.symmetric(horizontal: 32),
                      padding: const EdgeInsets.symmetric(horizontal: 26),
                      decoration: const BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage("assets/png/text.png"),
                          fit: BoxFit.fill,
                        ),
                      ),
                      child: TextField(
                        controller: _otpCtrl,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                        ),
                        decoration: const InputDecoration(
                          hintText: "Enter OTP",
                          hintStyle: TextStyle(
                            color: Colors.black54,
                            fontWeight: FontWeight.w900,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 13),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: textWidth,
                      margin: const EdgeInsets.symmetric(horizontal: 32),
                      padding: const EdgeInsets.symmetric(horizontal: 26),
                      decoration: const BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage("assets/png/text.png"),
                          fit: BoxFit.fill,
                        ),
                      ),
                      child: TextField(
                        controller: _passCtrl,
                        obscureText: _obscure,
                        decoration: InputDecoration(
                          hintText: "Enter New Password",
                          hintStyle: TextStyle(
                            color: Colors.black54,
                            fontWeight: FontWeight.w900,
                          ),

                          suffixIcon: IconButton(
                            onPressed:
                                () => setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Colors.black54,
                            ),
                          ),
                          contentPadding: EdgeInsets.symmetric(vertical: 13),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // GradientButton(
                    //   text: "Xác nhận",
                    //   onPressed: _isLoading ? null : _submit,
                    //   gradient: grad,
                    //   loading: _isLoading,
                    //   height: 56,
                    // ),
                    GestureDetector(
                      onTap: () {
                        if (!_isLoading) {
                          _submit();
                        }
                      },
                      onTapDown: (_) => setState(() => _submitScale = 0.9),
                      onTapUp: (_) => setState(() => _submitScale = 1.0),
                      onTapCancel: () => setState(() => _submitScale = 1.0),
                      child: AnimatedScale(
                        scale: _submitScale,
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
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => context.go('/login'),
                      child: const Text("Quay lại đăng nhập"),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Glow + Glass helpers ---
class _GlowCircle extends StatelessWidget {
  final Color color;
  final double size;
  const _GlowCircle({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, Colors.transparent],
            radius: 0.7,
          ),
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<GamePalette>();
    final glassBg = palette?.glassBackground ?? const Color(0x0FFFFFFF);
    final glassBorder = palette?.glassBorder ?? const Color(0x2EFFFFFF);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: glassBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: glassBorder, width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}
