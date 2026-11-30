import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/game_data.dart';
import 'models/game_models.dart';
import 'screens/auth_screen.dart';
import 'screens/main_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: GameZoneColors.surface,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const GameZoneApp());
}

class GameZoneApp extends StatefulWidget {
  const GameZoneApp({super.key});

  @override
  State<GameZoneApp> createState() => _GameZoneAppState();
}

class _GameZoneAppState extends State<GameZoneApp> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  UserProfile? _authenticatedUser;

  void _showSnackBar(String message) {
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: GameZoneColors.surfaceContainerHigh,
        ),
      );
  }

  void _loginAsGuest() {
    setState(() {
      _authenticatedUser = getInitialUser();
    });
  }

  void _loginWithUser(UserProfile user) {
    setState(() {
      _authenticatedUser = user;
    });
  }

  void _logout() {
    setState(() {
      _authenticatedUser = null;
    });
    _showSnackBar('Sesión cerrada correctamente');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GameZone',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messengerKey,
      theme: AppTheme.darkTheme,
      home: _authenticatedUser == null
          ? AuthScreen(
              onLoginSuccess: _loginWithUser,
              onExploreAsGuest: _loginAsGuest,
              onShowSnackBar: _showSnackBar,
            )
          : MainScreen(
              user: _authenticatedUser!,
              onLogout: _logout,
            ),
    );
  }
}
