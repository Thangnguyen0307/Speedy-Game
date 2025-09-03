import 'package:go_router/go_router.dart';
import 'package:testdemo/main.dart';
import 'package:testdemo/model/auth/user_Auth/Forgot_Pass_Screen.dart';
import 'package:testdemo/model/auth/user_Auth/Login_Screen.dart';
import 'package:testdemo/model/auth/user_Auth/Register_Screen.dart';
import 'package:testdemo/model/auth/user_Auth/Reset_Pass_Otp_Screen.dart';
import 'package:testdemo/model/auth/user_Auth/Verify_Otp.dart';
import 'package:testdemo/model/home/Splash_Screen.dart';
import 'package:testdemo/model/home/screens/Banner_App.dart';
import 'package:testdemo/model/home/screens/setting/Change_Password_Screen.dart';
import 'package:testdemo/model/home/screens/setting/Checkin_history_Screen.dart';
import 'package:testdemo/model/home/screens/setting/Edit_Profile_Screen.dart';
import 'package:testdemo/model/home/screens/setting/Game_History_Screen.dart';
import 'package:testdemo/model/home/screens/Game_Lobby_Room_Screen.dart';
import 'package:testdemo/model/home/screens/Game_Room_Select_Screen.dart';
import 'package:testdemo/model/home/screens/Home_Screen.dart';
import 'package:testdemo/model/home/screens/Lobby_List_Screen.dart';
import 'package:testdemo/model/home/screens/setting/Profile_Screen.dart';
import 'package:testdemo/model/home/screens/setting/Setting_Screen.dart';
import 'package:testdemo/model/home/screens/Start_Game_Screen.dart';

final router = GoRouter(
  navigatorKey: navigatorKey,
  routes: [
    GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
    GoRoute(path: '/banner', builder: (_, __) => const BannerApp()),
    GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
    GoRoute(path: '/setting', builder: (_, __) => const SettingScreen()),
    GoRoute(
      path: '/change-password',
      builder: (_, __) => const ChangePasswordScreen(),
    ),
    GoRoute(
      path: '/history-checkin',
      builder: (_, __) => const CheckinHistoryScreen(),
    ),
    GoRoute(
      path: '/history-game',
      builder: (_, __) => const GameHistoryScreen(),
    ),
    GoRoute(
      path: '/edit-profile',
      builder: (_, __) => const EditProfileScreen(),
    ),
    GoRoute(
      path: '/select-room',
      builder: (_, __) => const GameRoomSelectScreen(),
    ),
    GoRoute(
      path: '/select-room-lobby',
      builder: (_, __) => const GameLobbyRoomScreen(),
    ),
    GoRoute(path: '/lobby-list', builder: (_, __) => const LobbyListScreen()),
    // GoRoute(
    //   path: '/lobby-list',
    //   builder: (context, state) {
    //     return LobbyListScreen();
    //   },
    // ),
    GoRoute(
      path: '/start-game',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        final lobbyId = extra['lobbyId'] as String;
        final mapSize = extra['mapSize'] as String;
        final initialLobby = extra['initialLobby'] as Map<String, dynamic>?;

        return StartGameScreen(
          lobbyId: lobbyId,
          mapSize: mapSize,
          initialLobby: initialLobby,
        );
      },
    ),

    GoRoute(
      path: '/verify-otp',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return OtpVerifyScreen(email: extra['email']);
      },
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/reset-password-otp',
      builder:
          (context, state) =>
              ResetPasswordOtpScreen(email: state.extra as String),
    ),
  ],
);
