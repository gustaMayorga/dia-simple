import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'providers/help_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => HelpProvider(),
      child: const DiaSimpleApp(),
    ),
  );
}

class DiaSimpleApp extends StatefulWidget {
  const DiaSimpleApp({super.key});

  @override
  State<DiaSimpleApp> createState() => _DiaSimpleAppState();
}

class _DiaSimpleAppState extends State<DiaSimpleApp> {
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    final userId = prefs.getInt('user_id');
    if (token != null && token.isNotEmpty && userId != null) {
      setState(() {
        _isLoggedIn = true;
        _userId = userId;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Día Simple',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
      home: _isLoggedIn ? HomeScreen(userId: _userId!) : const LoginScreen(),
    );
  }
}

int? _userId;
