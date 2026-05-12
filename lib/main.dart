import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'services/auth_service.dart';
import 'utils/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authService = AuthService();
  final isLoggedIn = await authService.isLoggedIn();

  runApp(WatchMeApp(isLoggedIn: isLoggedIn));
}

class WatchMeApp extends StatefulWidget {
  final bool isLoggedIn;

  const WatchMeApp({this.isLoggedIn = false, super.key});

  @override
  State<WatchMeApp> createState() => _WatchMeAppState();
}

class _WatchMeAppState extends State<WatchMeApp> {
  late bool _isLoggedIn;

  @override
  void initState() {
    super.initState();
    _isLoggedIn = widget.isLoggedIn;
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(COLOR_BACKGROUND),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(COLOR_SURFACE),
        foregroundColor: Color(COLOR_TEXT),
        elevation: 4,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: const Color(COLOR_SURFACE),
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BORDER_RADIUS),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(COLOR_PRIMARY),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: const Color(COLOR_PRIMARY),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(COLOR_SURFACE),
        labelStyle: const TextStyle(
          color: Color(COLOR_TEXT_SECONDARY),
        ),
        hintStyle: const TextStyle(
          color: Color(COLOR_TEXT_SECONDARY),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(COLOR_TEXT_SECONDARY),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(COLOR_TEXT_SECONDARY),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(COLOR_PRIMARY),
            width: 2,
          ),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: Color(COLOR_SURFACE),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: Color(COLOR_SURFACE),
        contentTextStyle: TextStyle(
          color: Color(COLOR_TEXT),
        ),
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: Color(COLOR_TEXT),
          fontWeight: FontWeight.bold,
        ),
        displayMedium: TextStyle(
          color: Color(COLOR_TEXT),
          fontWeight: FontWeight.bold,
        ),
        displaySmall: TextStyle(
          color: Color(COLOR_TEXT),
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: Color(COLOR_TEXT),
          fontWeight: FontWeight.bold,
        ),
        headlineSmall: TextStyle(
          color: Color(COLOR_TEXT),
          fontWeight: FontWeight.bold,
        ),
        titleLarge: TextStyle(
          color: Color(COLOR_TEXT),
          fontWeight: FontWeight.bold,
        ),
        titleMedium: TextStyle(
          color: Color(COLOR_TEXT),
          fontWeight: FontWeight.w600,
        ),
        titleSmall: TextStyle(
          color: Color(COLOR_TEXT),
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: Color(COLOR_TEXT),
        ),
        bodyMedium: TextStyle(
          color: Color(COLOR_TEXT),
        ),
        bodySmall: TextStyle(
          color: Color(COLOR_TEXT_SECONDARY),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: APP_NAME,
      theme: _buildDarkTheme(),
      home: _isLoggedIn
          ? DashboardScreen(
              onLogout: () {
                setState(() => _isLoggedIn = false);
              },
            )
          : LoginScreen(
              onLoginSuccess: () {
                setState(() => _isLoggedIn = true);
              },
            ),
      debugShowCheckedModeBanner: false,
    );
  }
}
