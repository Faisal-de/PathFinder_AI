import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:pathfinder_ai/firebase_options.dart';
import 'package:pathfinder_ai/screens/login_screen.dart';
import 'package:pathfinder_ai/screens/main_shell.dart';
import 'package:pathfinder_ai/services/auth_service.dart';
import 'package:pathfinder_ai/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const PathFinderApp());
}

/// App root. Keeps signed-in users logged in until they manually sign out.
class PathFinderApp extends StatelessWidget {
  const PathFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = AuthService.currentUser != null;
    return MaterialApp(
      title: 'PathFinder AI',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: isLoggedIn ? const MainShell() : const LoginScreen(),
    );
  }
}
