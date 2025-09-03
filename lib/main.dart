import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testdemo/app/ads/AppOpenAdManager.dart';
import 'package:testdemo/app/env/env.dart';
import 'package:testdemo/app/route.dart';
import 'package:testdemo/app/theme.dart';
import 'package:testdemo/model/auth/service/Socket_Service.dart';
import 'package:testdemo/model/auth/state/Sound_Provider.dart';
import 'package:testdemo/model/auth/state/User_Provider.dart';
import 'package:flutter/foundation.dart';
import 'package:testdemo/share/type/data/DBHelper.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  // final db = DBHelper();

  // final count = await db.increaseLaunchCount();
  // print("App launch count = $count");

  AppOpenAdManager.loadAd(showOnLoad: true);

  await Firebase.initializeApp();
  Environment.setProd();
  SocketService().onKick = () {
    final ctx = navigatorKey.currentContext;
    if (ctx == null) return;

    AppTheme.showAppDialog(
      ctx,
      title: "You have been kicked",
      message: "Your account is logged in from another device.",
      buttons: [
        DialogButton(
          text: "OK",
          isPrimary: true,
          onPressed: () async {
            // Clear dữ liệu local
            final prefs = await SharedPreferences.getInstance();
            await prefs.remove('user');

            // Clear UserProvider
            Provider.of<UserProvider>(ctx, listen: false).clearAuthData();

            // Đóng dialog
            Navigator.of(ctx).pop();

            // Quay về login
            GoRouter.of(ctx).go('/login');
          },
        ),
      ],
      stackButtonsVertically: false,
    );
  };
  final userProvider = UserProvider();
  await userProvider.loadFromPrefs();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => userProvider),
        ChangeNotifierProvider(create: (_) => SoundProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Speedy Clicker',
      theme: AppTheme.darkTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      routerConfig: router,
    );
  }
}
