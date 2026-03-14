import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Import this
import 'services/api_service.dart';
import 'screens/login_screen.dart';
import 'screens/intern_dashboard.dart';
import 'screens/admin_dashboard.dart';
import 'screens/subadmin_dashboard.dart';
import 'services/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize API Service
  final apiService = ApiService();
  await apiService.init();

  // 2. Check for saved login session
  final prefs = await SharedPreferences.getInstance();
  final String? savedEmpId = prefs.getString('emp_id');
  final String? savedRole = prefs.getString('role');

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiService>.value(value: apiService),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: AttendanceApp(
        initialEmpId: savedEmpId,
        initialRole: savedRole,
      ),
    ),
  );
}

class AttendanceApp extends StatelessWidget {
  final String? initialEmpId;
  final String? initialRole;

  const AttendanceApp({super.key, this.initialEmpId, this.initialRole});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GS Sync',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),

      themeMode: context.watch<ThemeProvider>().themeMode,
      // 3. Decide which screen to show based on saved data
      home: _getInitialScreen(),
    );
  }

  Widget _getInitialScreen() {
    // If no saved data, go to Login
    if (initialEmpId == null || initialRole == null) {
      return const LoginScreen();
    }

    // If saved data exists, go to specific Dashboard
    switch (initialRole) {
      case 'admin':
        return const AdminDashboard();
      case 'subadmin':
        return const SubAdminDashboard();
      default:
        return InternDashboard(empId: initialEmpId!);
    }
  }
}