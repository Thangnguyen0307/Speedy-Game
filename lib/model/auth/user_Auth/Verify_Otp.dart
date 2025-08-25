import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:testdemo/model/auth/service/Auth_Service.dart';
import 'package:testdemo/app/theme.dart';
import 'package:testdemo/model/auth/state/Sound_Provider.dart'; // AppTheme + GamePalette (extension)

class OtpVerifyScreen extends StatefulWidget {
  final String email;
  const OtpVerifyScreen({super.key, required this.email});

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  final _otpCtrl = TextEditingController();
  bool _isLoading = false;
  int _countdown = 300;
  Timer? _timer;
  double _submitScale = 1.0;
  double _leadingScale = 1.0;
  double _actionScale = 1.0;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _countdown = 300);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown == 0) {
        timer.cancel();
      } else {
        if (mounted) setState(() => _countdown--);
      }
    });
  }

  Future<void> _verifyOtp() async {
    if (_otpCtrl.text.trim().isEmpty) {
      await AppTheme.showAppDialog(
        context,
        title: 'Thiếu OTP',
        message: 'Vui lòng nhập mã OTP.',
        buttonText: 'Đóng',
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final success = await AuthService().verifyEmailOtp(
        widget.email,
        _otpCtrl.text.trim(),
      );
      if (success) {
        if (!mounted) return;
        await AppTheme.showAppDialog(
          context,
          title: 'Thành công',
          message: 'Xác minh email thành công.',
          buttonText: 'Tiếp tục',
        );
        if (!mounted) return;
        context.go('/login');
      } else {
        await AppTheme.showAppDialog(
          context,
          title: 'Sai OTP',
          message: 'Mã OTP không đúng hoặc đã hết hạn.',
          buttonText: 'Thử lại',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resendOtp() async {
    final success = await AuthService().resendOtp(widget.email);
    if (success) {
      _startCountdown();
      await AppTheme.showAppDialog(
        context,
        title: 'Đã gửi',
        message: 'OTP mới đã được gửi tới email.',
        buttonText: 'OK',
      );
    } else {
      await AppTheme.showAppDialog(
        context,
        title: 'Lỗi',
        message: 'Không thể gửi lại OTP. Vui lòng thử lại.',
        buttonText: 'Đóng',
      );
    }
  }

  @override
  void dispose() {
    _otpCtrl.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<GamePalette>();
    final grad =
        palette?.primaryGradient ??
        const [Color(0xFF00E5FF), Color(0xFF0099FF)];

    final canResend = _countdown == 0;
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
                width: containerWidth,
                height: containerHeight,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/png/container.png'),
                    fit: BoxFit.fill,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Verify email',
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge?.copyWith(color: Colors.black),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Enter OTP sent to: ${widget.email}',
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
                      child: TextField(
                        controller: _otpCtrl,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        decoration: const InputDecoration(
                          hintText: 'Enter OTP',
                          hintStyle: TextStyle(
                            color: Colors.black54,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                    // GradientButton(
                    //   text: 'Xác minh',
                    //   onPressed: _isLoading ? null : _verifyOtp,
                    //   gradient: grad,
                    //   loading: _isLoading,
                    //   height: 56,
                    // ),
                    GestureDetector(
                      onTap: () {
                        if (!_isLoading) {
                          _verifyOtp();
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

                    // Resend
                    TextButton(
                      onPressed: canResend ? _resendOtp : null,
                      child: Text(
                        canResend
                            ? 'Resend OTP'
                            : 'Can Resend in $_countdown seconds',
                      ),
                    ),

                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: () => context.go('/login'),
                      child: const Text('Change email / Login'),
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

// ---- Shared UI helpers (đồng bộ với các màn khác) ----

class GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final List<Color> gradient;
  final bool loading;
  final double height;

  const GradientButton({
    super.key,
    required this.text,
    required this.onPressed,
    required this.gradient,
    this.loading = false,
    this.height = 56,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null;
    final colors =
        isDisabled
            ? [Colors.white.withOpacity(0.12), Colors.white.withOpacity(0.08)]
            : gradient;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 120),
      opacity: isDisabled ? 0.7 : 1,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: isDisabled ? null : onPressed,
          borderRadius: BorderRadius.circular(16),
          splashColor: Colors.white.withOpacity(0.12),
          highlightColor: Colors.white.withOpacity(0.06),
          child: Ink(
            height: height,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: colors.last.withOpacity(0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Center(
              child:
                  loading
                      ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                      : Text(
                        text,
                        style: Theme.of(
                          context,
                        ).textTheme.labelLarge?.copyWith(color: Colors.white),
                      ),
            ),
          ),
        ),
      ),
    );
  }
}
