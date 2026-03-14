import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/models.dart';
import 'login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/theme_provider.dart';

class InternDashboard extends StatefulWidget {
  final String empId;
  const InternDashboard({super.key, required this.empId});

  @override
  State<InternDashboard> createState() => _InternDashboardState();
}

class _InternDashboardState extends State<InternDashboard> {
  late Future<InternDetails> _detailsFuture;
  late Future<Map<String, dynamic>> _statusFuture;
  late Future<Map<String, dynamic>> _hoursFuture;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    final api = Provider.of<ApiService>(context, listen: false);
    setState(() {
      _detailsFuture = api.getInternDetails(widget.empId);
      _statusFuture = api.getLoginStatus(widget.empId);
      _hoursFuture = api.getWeeklyHours(widget.empId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('Intern Dashboard'),
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 1,
        actions: [

          // 🌙 Dark Mode Toggle
          IconButton(
            icon: Icon(
              context.watch<ThemeProvider>().isDarkMode
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: () {
              context.read<ThemeProvider>().toggleTheme();
            },
          ),

          // Logout button
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: () async {
              await Provider.of<ApiService>(context, listen: false).logout();

              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('emp_id');
              await prefs.remove('role');

              if (mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refreshData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildProfileCard(),
              const SizedBox(height: 16),
              _buildStatusCard(),
              const SizedBox(height: 16),
              _buildHoursCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    return FutureBuilder<InternDetails>(
      future: _detailsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) return Text('Error loading profile: ${snapshot.error}');

        final intern = snapshot.data!;
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? Theme.of(context).colorScheme.surfaceContainerHighest
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, spreadRadius: 1)],
          ),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: Colors.blue[100],
                backgroundImage: intern.photo != null ? NetworkImage(intern.photo!) : null,
                child: intern.photo == null ? Text(intern.name.isNotEmpty ? intern.name[0] : '?', style: const TextStyle(fontSize: 24)) : null,
              ),
              const SizedBox(height: 8),
              Text(intern.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(intern.empId, style: const TextStyle(color: Colors.grey)),
              const Divider(height: 24),
              _buildInfoRow('Role', intern.role),
              _buildInfoRow('Email', intern.email),
              _buildInfoRow('Mobile', intern.mobile),
              _buildInfoRow('Emergency', intern.emergencyMobile),
              _buildInfoRow('Address', intern.address),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _statusFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final data = snapshot.data!;
        final isLoggedIn = data['status'] == true;
        final lastSeen = data['last_seen'] ?? 'N/A';

        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? Theme.of(context).colorScheme.surfaceContainerHighest
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, spreadRadius: 1)],
          ),
          child: ListTile(
            leading: Icon(
              isLoggedIn ? Icons.circle : Icons.circle,
              color: isLoggedIn ? Colors.green : Colors.red,
              size: 20,
            ),
            title: Text(isLoggedIn ? "Logged In" : "Not Logged In",
                style: TextStyle(fontWeight: FontWeight.bold, color: isLoggedIn ? Colors.green : Colors.red)),
            subtitle: Text("Last activity: $lastSeen"),
          ),
        );
      },
    );
  }

  Widget _buildHoursCard() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _hoursFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final data = snapshot.data!;
        final total = data['total_hours'];
        final daily = data['daily_hours'] as Map<String, dynamic>? ?? {};

        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? Theme.of(context).colorScheme.surfaceContainerHighest
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, spreadRadius: 1)],
          ),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Weekly Hours", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text("Total: $total hrs", style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 10),
              // Filter or sort keys if necessary, here we assume API order or arbitrary
              ...daily.entries.map((e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(e.key, style: const TextStyle(fontSize: 14)), // e.g., "Monday"
                    Text("${e.value} hrs", style: const TextStyle(fontWeight: FontWeight.w500)),
                  ],
                ),
              )),
              // const Divider(height: 24),
              // const Text("", style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic)),
            ],
          ),
        );
      },
    );
  }
}