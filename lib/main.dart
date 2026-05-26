import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/notification_service.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/permission_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await NotificationService().init();

  // Print FCM token for testing Push Notifications
  final fcmToken = await NotificationService().getFCMToken();
  debugPrint('================ FCM TOKEN ================');
  debugPrint(fcmToken);
  debugPrint('===========================================');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TODO App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasData && snapshot.data != null) {
          return PermissionGate(user: snapshot.data!);
        }
        return const LoginScreen();
      },
    );
  }
}

// Shows permission screen once on first launch, then goes to HomeScreen
class PermissionGate extends StatefulWidget {
  final User user;
  const PermissionGate({super.key, required this.user});

  @override
  State<PermissionGate> createState() => _PermissionGateState();
}

class _PermissionGateState extends State<PermissionGate> {
  bool _checkingPerm = true;
  bool _needsPermission = false;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    final prefs = await SharedPreferences.getInstance();
    final asked = prefs.getBool('notification_permission_asked') ?? false;
    setState(() {
      _needsPermission = !asked;
      _checkingPerm = false;
    });
  }

  Future<void> _onPermissionDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notification_permission_asked', true);
    setState(() => _needsPermission = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingPerm) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_needsPermission) {
      return NotificationPermissionScreen(onDone: _onPermissionDone);
    }
    return HomeScreen(user: widget.user);
  }
}
