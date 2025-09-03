import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:testdemo/app/ads/FooterAdManager.dart';
import 'package:testdemo/app/theme.dart';
import 'package:testdemo/model/auth/service/Auth_Service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  double _registerScale = 1.0;

  bool _isLoading = false;
  bool _obscure1 = true;
  bool _obscure2 = true;

  Future<void> _doRegister() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final authService = AuthService();
      await authService.register(
        _usernameCtrl.text.trim(),
        _emailCtrl.text.trim(),
        _passwordCtrl.text.trim(),
      );

      if (!mounted) return;
      context.push('/verify-otp', extra: {'email': _emailCtrl.text.trim()});
    } catch (e) {
      if (!mounted) return;
      await AppTheme.showAppDialog(
        context,
        title: "Register Failed",
        message: e.toString(),
        buttons: [
          DialogButton(
            text: "Cancel",
            onPressed: () => Navigator.pop(context),
            isPrimary: true,
          ),
        ],
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/png/banner.png', fit: BoxFit.cover),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      /// Logo
                      SizedBox(
                        width: buttonWidth,
                        height: buttonWidth,
                        child: Image.asset('assets/image/LogoAppCut.png'),
                      ),
                      const SizedBox(height: 24),

                      /// Username
                      _buildInput(
                        controller: _usernameCtrl,
                        hint: 'Username',
                        icon: Icons.person,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Username cannot be empty";
                          }
                          if (value.length > 20) {
                            return "Username must be at most 20 characters";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      /// Email
                      _buildInput(
                        controller: _emailCtrl,
                        hint: 'Email',
                        icon: Icons.email,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),

                      /// Password
                      _buildInput(
                        controller: _passwordCtrl,
                        hint: 'Password',
                        icon: Icons.lock,
                        obscure: _obscure1,
                        toggle: () => setState(() => _obscure1 = !_obscure1),
                      ),
                      const SizedBox(height: 16),

                      /// Confirm Password
                      _buildInput(
                        controller: _confirmPasswordCtrl,
                        hint: 'Confirm Password',
                        icon: Icons.lock,
                        obscure: _obscure2,
                        toggle: () => setState(() => _obscure2 = !_obscure2),
                        confirm: true,
                      ),
                      const SizedBox(height: 24),

                      /// Button Đăng ký
                      GestureDetector(
                        onTap: _isLoading ? null : _doRegister,
                        onTapDown: (_) => setState(() => _registerScale = 0.9),
                        onTapUp: (_) => setState(() => _registerScale = 1.0),
                        onTapCancel: () => setState(() => _registerScale = 1.0),
                        child: AnimatedScale(
                          scale: _registerScale,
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
                                      'Register',
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      /// Chuyển qua Login
                      TextButton(
                        onPressed: () => context.go('/login'),
                        child: const Text(
                          'You have an account? Login',
                          style: TextStyle(
                            color: Colors.black54,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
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

  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    VoidCallback? toggle,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    bool confirm = false,
  }) {
    double screenWidth = MediaQuery.of(context).size.width;
    double textWidth = screenWidth * 0.9;
    if (textWidth > 450) {
      textWidth = 450;
    }

    return Container(
      width: textWidth,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/png/text.png'),
          fit: BoxFit.fill,
        ),
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        validator: validator,
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w900,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 26,
            vertical: 20,
          ),
          suffixIcon:
              toggle != null
                  ? Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: IconButton(
                      onPressed: toggle,
                      icon: Icon(
                        obscure ? Icons.visibility : Icons.visibility_off,
                        color: Colors.black54,
                      ),
                    ),
                  )
                  : null,
        ),
      ),
    );
  }
}
