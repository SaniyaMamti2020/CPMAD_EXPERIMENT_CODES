import 'package:flutter/material.dart';
import 'package:ecom_app/screen/login_screen.dart';
import 'package:ecom_app/screen/splash_screen.dart';
import 'package:ecom_app/screen/dashboard_screen.dart';
import 'package:ecom_app/screen/registeration_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-Commerce App',

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
        useMaterial3: true,
      ),

      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegistrationScreen(),
      },

      onGenerateRoute: (settings) {
        if (settings.name == '/dashboard') {
          final args = settings.arguments;

          String username = 'User';

          if (args is Map<String, dynamic>) {
            username = args['username']?.toString() ?? 'User';
          }

          return MaterialPageRoute(
            builder: (context) => DashboardScreen(
              username: username,
            ),
          );
        }

        return null;
      },
    );
  }
}