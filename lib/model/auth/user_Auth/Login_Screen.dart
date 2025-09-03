import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testdemo/app/ads/FooterAdManager.dart';
import 'package:testdemo/app/theme.dart';
import 'package:testdemo/model/auth/service/Auth_Service.dart';
import 'package:testdemo/model/auth/state/User_Provider.dart';
import 'package:testdemo/share/type/data/DBHelper.dart';
import 'package:testdemo/share/type/model/Auth_Response_Model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscure = true;
  double _loginScale = 1.0;
  double _registerScale = 1.0;

  Future<void> _doLogin() async {
    setState(() => _isLoading = true);
    try {
      final authService = AuthService();
      final AuthResponseModel authData = await authService.login(
        _emailCtrl.text.trim(),
        _passwordCtrl.text.trim(),
      );

      Provider.of<UserProvider>(context, listen: false).setAuthData(
        accessToken: authData.accessToken,
        refreshToken: authData.refreshToken,
        user: authData.profile,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user', jsonEncode(authData.toJson()));
      print("Access Token: ${authData.accessToken}");

      final dbHelper = DBHelper();
      await dbHelper.saveLoginUser(authData.profile);

      if (!mounted) return;
      context.go('/banner');
    } catch (e) {
      if (!mounted) return;
      await AppTheme.showAppDialog(
        context,
        title: "Login Fail",
        message: "Incorrect email or password, please try again.",
        buttons: [
          DialogButton(
            text: "Close",
            isPrimary: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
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
          /// background toàn màn hình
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
                      /// logo
                      SizedBox(
                        width: buttonWidth,
                        height: buttonWidth,
                        child: Image.asset('assets/image/LogoAppCut.png'),
                      ),
                      const SizedBox(height: 30),

                      /// email
                      Container(
                        width: textWidth,
                        decoration: const BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage('assets/png/text.png'),
                            fit: BoxFit.fill,
                          ),
                        ),
                        child: TextFormField(
                          controller: _emailCtrl,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Email',
                            hintStyle: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w900,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 26,
                              vertical: 20,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      /// password
                      Container(
                        width: textWidth,
                        decoration: const BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage('assets/png/text.png'),
                            fit: BoxFit.fill,
                          ),
                        ),
                        child: TextFormField(
                          controller: _passwordCtrl,
                          obscureText: _obscure,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Password',
                            hintStyle: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w900,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 26,
                              vertical: 20,
                            ),
                            suffixIcon: Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: IconButton(
                                onPressed:
                                    () => setState(() => _obscure = !_obscure),
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          /// Nút Register (trái)
                          GestureDetector(
                            onTap: () => context.push('/register'),
                            onTapDown:
                                (_) => setState(() => _registerScale = 0.9),
                            onTapUp:
                                (_) => setState(() => _registerScale = 1.0),
                            onTapCancel:
                                () => setState(() => _registerScale = 1.0),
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
                                child: const Text(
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

                          /// Nút Login (phải)
                          GestureDetector(
                            onTap: _isLoading ? null : _doLogin,
                            onTapDown: (_) => setState(() => _loginScale = 0.9),
                            onTapUp: (_) => setState(() => _loginScale = 1.0),
                            onTapCancel:
                                () => setState(() => _loginScale = 1.0),
                            child: AnimatedScale(
                              scale: _loginScale,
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
                                          'Login',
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

                      /// Quên mật khẩu
                      TextButton(
                        onPressed: () => context.push('/forgot-password'),
                        child: const Text(
                          'Forgot password?',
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
}
