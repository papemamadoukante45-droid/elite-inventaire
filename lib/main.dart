import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StockFlow Premium',
      theme: ThemeData.light().copyWith(
          primaryColor: Colors.purple,
          scaffoldBackgroundColor: Colors.grey[50]),
      darkTheme: ThemeData.dark().copyWith(
          primaryColor: Colors.purple,
          scaffoldBackgroundColor: Colors.grey[900]),
      themeMode: ThemeMode.system,
      initialRoute: '/',
      routes: {
        '/': (context) => FutureBuilder(
              future: AuthService.getToken(),
              builder: (ctx, snap) => snap.connectionState ==
                      ConnectionState.waiting
                  ? Scaffold(body: Center(child: CircularProgressIndicator()))
                  : (snap.data != null ? DashboardScreen() : LoginScreen()),
            ),
        '/login': (context) => LoginScreen(),
        '/dashboard': (context) => DashboardScreen(),
      },
    );
  }
}
