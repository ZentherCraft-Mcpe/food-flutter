
import 'package:flutter/material.dart';

import 'pages/login_page.dart';
import 'pages/shop_page.dart';
import 'pages/admin_dashboard_page.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AuthService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Nasi & Pasta Menu',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<Widget> destination;

  @override
  void initState() {
    super.initState();
    destination = checkLogin();
  }

  Future<Widget> checkLogin() async {
    if (AuthService.token == null) {
      return const LoginPage();
    }

    try {
      final profile = await AuthService.getProfile();

      final data = profile['data'];
      final user = profile['user'] ??
          (data is Map
              ? (data['user'] ?? data)
              : profile);

      final role = user is Map
          ? user['role']?.toString()
          : null;

      if (role == 'admin') {
        return const AdminDashboardPage();
      }

      return const ShopPage();
    } catch (e) {
      await AuthService.clearSession();
      return const LoginPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: destination,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        return snapshot.data ?? const LoginPage();
      },
    );
  }
}