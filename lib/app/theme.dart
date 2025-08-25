import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:testdemo/model/home/widget/Common_UI.dart';

class GamePalette extends ThemeExtension<GamePalette> {
  final List<Color> primaryGradient;
  final List<Color> dangerGradient;
  final Color glassBackground;
  final Color glassBorder;
  final Color glowCyan;
  final Color glowPink;

  const GamePalette({
    required this.primaryGradient,
    required this.dangerGradient,
    required this.glassBackground,
    required this.glassBorder,
    required this.glowCyan,
    required this.glowPink,
  });

  @override
  GamePalette copyWith({
    List<Color>? primaryGradient,
    List<Color>? dangerGradient,
    Color? glassBackground,
    Color? glassBorder,
    Color? glowCyan,
    Color? glowPink,
  }) {
    return GamePalette(
      primaryGradient: primaryGradient ?? this.primaryGradient,
      dangerGradient: dangerGradient ?? this.dangerGradient,
      glassBackground: glassBackground ?? this.glassBackground,
      glassBorder: glassBorder ?? this.glassBorder,
      glowCyan: glowCyan ?? this.glowCyan,
      glowPink: glowPink ?? this.glowPink,
    );
  }

  @override
  ThemeExtension<GamePalette> lerp(
    ThemeExtension<GamePalette>? other,
    double t,
  ) {
    if (other is! GamePalette) return this;
    Color lerpColor(Color a, Color b) => Color.lerp(a, b, t)!;
    List<Color> lerpGrad(List<Color> a, List<Color> b) =>
        List<Color>.generate(a.length, (i) => Color.lerp(a[i], b[i], t)!);

    return GamePalette(
      primaryGradient: lerpGrad(primaryGradient, other.primaryGradient),
      dangerGradient: lerpGrad(dangerGradient, other.dangerGradient),
      glassBackground: lerpColor(glassBackground, other.glassBackground),
      glassBorder: lerpColor(glassBorder, other.glassBorder),
      glowCyan: lerpColor(glowCyan, other.glowCyan),
      glowPink: lerpColor(glowPink, other.glowPink),
    );
  }
}

class AppTheme {
  // Tông tối chủ đạo
  static const Color _bg = Color(0xFF0B1020);
  static const Color _surface = Color(0xFF0A0F1A);
  static const Color _primary = Color.fromARGB(255, 63, 1, 104); // cyan
  static const Color _secondary = Color(0xFFFF3D6E); // pink-red
  static const Color _onDark = Colors.white;

  static final ColorScheme _schemeDark = const ColorScheme.dark().copyWith(
    primary: _primary,
    secondary: _secondary,
    background: _bg,
    surface: _surface,
    onPrimary: Colors.black,
    onSecondary: Colors.white,
    onBackground: _onDark,
    onSurface: _onDark,
    error: const Color(0xFFFF5252),
    onError: Colors.white,
  );

  static TextTheme _textThemeDark() {
    final base = ThemeData(brightness: Brightness.dark).textTheme;
    // Be Vietnam Pro cho tiếng Việt cân đối, rõ ràng
    return GoogleFonts.beVietnamProTextTheme(base)
        .apply(
          bodyColor: _onDark.withOpacity(0.92),
          displayColor: _onDark.withOpacity(0.92),
        )
        .copyWith(
          titleLarge: GoogleFonts.beVietnamPro(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
            color: _onDark.withOpacity(0.96),
          ),
          titleMedium: GoogleFonts.beVietnamPro(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
            color: _onDark.withOpacity(0.96),
          ),
          bodyLarge: GoogleFonts.beVietnamPro(fontSize: 16, height: 1.25),
          bodyMedium: GoogleFonts.beVietnamPro(fontSize: 14, height: 1.25),
          labelLarge: GoogleFonts.beVietnamPro(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        );
  }

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: _bg,
    colorScheme: _schemeDark,
    textTheme: _textThemeDark(),
    // Tắt tint M3 để giữ màu gốc bề mặt kính

    // AppBar trong suốt, chữ rõ nét
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.black.withOpacity(0.25),
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.beVietnamPro(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: _onDark,
      ),
      systemOverlayStyle: SystemUiOverlayStyle.light,
      iconTheme: const IconThemeData(color: Colors.white),
    ),

    // Icon mặc định
    iconTheme: const IconThemeData(color: Colors.white),

    // ListTile gọn, padding hợp lý
    listTileTheme: ListTileThemeData(
      iconColor: Colors.white.withOpacity(0.9),
      textColor: Colors.white,
      dense: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    ),

    // Card kính mờ (glass)
    cardTheme: CardThemeData(
      color: Colors.white.withOpacity(0.06),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: EdgeInsets.zero,
    ),

    // // Nút mặc định: phẳng, tối giản (nút gradient dùng custom GameButton)
    // elevatedButtonTheme: ElevatedButtonThemeData(
    //   style: ButtonStyle(
    //     minimumSize: const MaterialStatePropertyAll(Size(double.infinity, 48)),
    //     padding: const MaterialStatePropertyAll(
    //       EdgeInsets.symmetric(horizontal: 16),
    //     ),
    //     shape: MaterialStatePropertyAll(
    //       RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    //     ),
    //     backgroundColor: MaterialStateProperty.resolveWith((states) {
    //       if (states.contains(MaterialState.disabled)) {
    //         return Colors.white.withOpacity(0.06);
    //       }
    //       return const Color(0xFF151A2A);
    //     }),
    //     foregroundColor: const MaterialStatePropertyAll(Colors.white),
    //     overlayColor: MaterialStatePropertyAll(Colors.white.withOpacity(0.08)),
    //     elevation: const MaterialStatePropertyAll(0),
    //   ),
    // ),
    // textButtonTheme: TextButtonThemeData(
    //   style: ButtonStyle(
    //     foregroundColor: const MaterialStatePropertyAll(_primary),
    //     overlayColor: MaterialStatePropertyAll(_primary.withOpacity(0.1)),
    //     shape: MaterialStatePropertyAll(
    //       RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    //     ),
    //   ),
    // ),
    // outlinedButtonTheme: OutlinedButtonThemeData(
    //   style: ButtonStyle(
    //     minimumSize: const MaterialStatePropertyAll(Size(double.infinity, 48)),
    //     foregroundColor: const MaterialStatePropertyAll(Colors.white),
    //     side: MaterialStatePropertyAll(
    //       BorderSide(color: Colors.white.withOpacity(0.18), width: 1),
    //     ),
    //     shape: MaterialStatePropertyAll(
    //       RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    //     ),
    //     overlayColor: MaterialStatePropertyAll(Colors.white.withOpacity(0.06)),
    //   ),
    // ),

    // TextField tối + viền mảnh + accent khi focus
    // inputDecorationTheme: InputDecorationTheme(
    //   isDense: true,
    //   filled: true,
    //   fillColor: Colors.white.withOpacity(0.06),
    //   hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
    //   labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
    //   prefixIconColor: Colors.white.withOpacity(0.8),
    //   suffixIconColor: Colors.white.withOpacity(0.8),
    //   contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    //   border: OutlineInputBorder(
    //     borderRadius: BorderRadius.circular(14),
    //     borderSide: BorderSide(color: Colors.white.withOpacity(0.12), width: 1),
    //   ),
    //   enabledBorder: OutlineInputBorder(
    //     borderRadius: BorderRadius.circular(14),
    //     borderSide: BorderSide(color: Colors.white.withOpacity(0.12), width: 1),
    //   ),
    //   focusedBorder: OutlineInputBorder(
    //     borderRadius: BorderRadius.circular(14),
    //     borderSide: const BorderSide(color: _primary, width: 1.2),
    //   ),
    //   errorBorder: OutlineInputBorder(
    //     borderRadius: BorderRadius.circular(14),
    //     borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
    //   ),
    // ),

    // Snackbar gọn
    snackBarTheme: SnackBarThemeData(
      backgroundColor: const Color(0xFF12172A),
      contentTextStyle: GoogleFonts.beVietnamPro(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white.withOpacity(0.2),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      titleTextStyle: GoogleFonts.beVietnamPro(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
      contentTextStyle: GoogleFonts.beVietnamPro(
        fontSize: 15,
        color: Colors.white.withOpacity(0.85),
      ),
    ),

    dividerTheme: DividerThemeData(
      color: Colors.white.withOpacity(0.12),
      thickness: 1,
      space: 16,
    ),

    // Drawer mặc định trong suốt (nền sẽ do Stack tự vẽ)
    drawerTheme: const DrawerThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
    ),

    // Token tùy biến cho UI game
    extensions: const <ThemeExtension<dynamic>>[
      GamePalette(
        primaryGradient: [Color.fromARGB(255, 255, 0, 251), Color(0xFF0099FF)],
        dangerGradient: [Color(0xFFFF6A00), Color(0xFFFF3D6E)],
        glassBackground: Color(0x0FFFFFFF), // ~6% trắng
        glassBorder: Color(0x2EFFFFFF), // ~18% trắng
        glowCyan: Color(0x3300E5FF),
        glowPink: Color(0x33FF3D6E),
      ),
    ],
  );

  // Dialog tiện ích (giữ đồng bộ theme)
  static Future<void> showAppDialog(
    BuildContext context, {
    required String title,
    String? message,
    Widget? content, // Thêm content
    String buttonText = "Đóng",
    List<DialogButton>? buttons,
    bool stackButtonsVertically = false,
  }) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    double eightWidth = screenWidth * 0.9;
    if (eightWidth > 400) eightWidth = 400;
    double fiveHeight = screenHeight * 0.5;
    if (fiveHeight > 1000) fiveHeight = 1000;

    return showDialog(
      context: context,
      builder:
          (_) => Dialog(
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 20,
            ),
            backgroundColor: Colors.transparent,
            child: Container(
              decoration: BoxDecoration(
                image: const DecorationImage(
                  image: AssetImage("assets/png/container.png"),
                  fit: BoxFit.fill,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  // Nếu content != null thì hiển thị content, nếu null thì hiển thị message
                  if (content != null)
                    DefaultTextStyle(
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                      child: content,
                    )
                  else if (message != null)
                    Text(
                      message,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 14,
                        color: Colors.black,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  const SizedBox(height: 15),
                  if (buttons != null)
                    Column(
                      children:
                          stackButtonsVertically
                              ? buttons
                                  .map(
                                    (b) => Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      child: b,
                                    ),
                                  )
                                  .toList()
                              : [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children:
                                      buttons
                                          .map(
                                            (b) => Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                  ),
                                              child: b,
                                            ),
                                          )
                                          .toList(),
                                ),
                              ],
                    )
                  else
                    DialogButton(
                      text: buttonText,
                      onPressed: () => Navigator.pop(context),
                    ),
                ],
              ),
            ),
          ),
    );
  }

  static Future<bool?> boolDialog(
    BuildContext context, {
    required String title,
    String? message,
    Widget? content,
    List<DialogButton>? buttons,
    bool stackButtonsVertically = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder:
          (_) => Dialog(
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 20,
            ),
            backgroundColor: Colors.transparent,
            child: Container(
              decoration: BoxDecoration(
                image: const DecorationImage(
                  image: AssetImage("assets/png/container.png"),
                  fit: BoxFit.fill,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  if (content != null)
                    DefaultTextStyle(
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                      child: content,
                    )
                  else if (message != null)
                    Text(
                      message,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 14,
                        color: Colors.black,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  const SizedBox(height: 15),
                  if (buttons != null)
                    Column(
                      children:
                          stackButtonsVertically
                              ? buttons
                                  .map(
                                    (b) => Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      child: b,
                                    ),
                                  )
                                  .toList()
                              : [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children:
                                      buttons
                                          .map(
                                            (b) => Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                  ),
                                              child: b,
                                            ),
                                          )
                                          .toList(),
                                ),
                              ],
                    )
                  else
                    DialogButton(
                      text: "OK",
                      onPressed: () => Navigator.pop(context, true),
                    ),
                ],
              ),
            ),
          ),
    );
  }
}

class DialogButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isPrimary;

  const DialogButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isPrimary = true,
  });

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<double> scaleNotifier = ValueNotifier(1.0);
    double screenWidth = MediaQuery.of(context).size.width;

    double threeWidth = screenWidth * 0.35;
    if (threeWidth > 250) {
      threeWidth = 250;
    }

    return GestureDetector(
      onTapDown: (_) => scaleNotifier.value = 0.9,
      onTapUp: (_) {
        scaleNotifier.value = 1.0;
        onPressed();
      },
      onTapCancel: () => scaleNotifier.value = 1.0,
      child: ValueListenableBuilder<double>(
        valueListenable: scaleNotifier,
        builder: (_, scale, __) {
          return AnimatedScale(
            scale: scale,
            duration: const Duration(milliseconds: 100),
            child: Container(
              height: 48,
              width: threeWidth,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(
                    isPrimary
                        ? "assets/png/button.png"
                        : "assets/png/button.png",
                  ),
                  fit: BoxFit.fill,
                ),
              ),
              child: Text(
                text,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: Colors.black),
              ),
            ),
          );
        },
      ),
    );
  }
}
