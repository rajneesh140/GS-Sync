import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/models.dart';
import 'login_screen.dart';
import '../services/theme_provider.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  // 1. Initialize to today's date
  DateTime _selectedDate = DateTime.now();
  List<DateAttendance> _attendance = [];
  bool _isLoading = false;

  // 2. Set to true so the UI knows to show the list/loading immediately
  bool _hasSearched = true;

  @override
  void initState() {
    super.initState();
    // 3. Automatically fetch today's data on screen load
    _fetchAttendance();
  }

  Future<void> _fetchAttendance() async {
    setState(() {
      _isLoading = true;
      _hasSearched = true;
    });
    try {
      final api = Provider.of<ApiService>(context, listen: false);
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
      final data = await api.getDateBasedAttendance(dateStr);
      setState(() => _attendance = data);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching data: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filter the lists for the Tabs
    final present = _attendance.where((e) => e.status == 'Present').toList();
    final absent = _attendance.where((e) => e.status == 'Absent').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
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
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Provider.of<ApiService>(context, listen: false).logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Date Selector Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 2)],
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        setState(() => _selectedDate = picked);
                        // Auto-fetch when user picks a new date
                        _fetchAttendance();
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: "Viewing Attendance For:",
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(DateFormat('dd MMM, yyyy').format(_selectedDate),
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          const Icon(Icons.calendar_today, size: 18, color: Colors.blue),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Manual Refresh Button
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15)
                  ),
                  onPressed: _fetchAttendance,
                  child: const Text('Refresh'),
                ),
              ],
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  Container(
                    color: Theme.of(context).colorScheme.surface,
                    child: TabBar(
                      labelColor: Colors.blue,
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: Colors.blue,
                      tabs: [
                        Tab(text: "Present", icon: Icon(Icons.check_circle_outline)),
                        Tab(text: "Absent", icon: Icon(Icons.highlight_off)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildList(present, isPresent: true),
                        _buildList(absent, isPresent: false),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<DateAttendance> list, {required bool isPresent}) {
    if (list.isEmpty && !_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isPresent ? Icons.people_outline : Icons.sentiment_very_satisfied,
                size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text("No employees ${isPresent ? 'present' : 'absent'} on this date",
                style: const TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: list.length,
      padding: const EdgeInsets.all(8),
      itemBuilder: (context, index) {
        final item = list[index];
        return Card(
          elevation: item.isActive ? 4 : 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: item.isActive ? const BorderSide(color: Colors.green, width: 1.5) : BorderSide.none,
          ),
          color: isPresent
              ? (Theme.of(context).brightness == Brightness.dark
              ? Theme.of(context).colorScheme.surfaceContainerHighest
              : Colors.white)
              : (Theme.of(context).brightness == Brightness.dark
              ? Theme.of(context).colorScheme.surfaceContainerHighest
              : Colors.red.shade100),
          child: ListTile(
            title: Row(
              children: [
                Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                if (item.isActive) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      "LIVE",
                      style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ]
              ],
            ),
            subtitle: Text("ID: ${item.empId}"),
            trailing: Text(
              item.loginHours,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: isPresent
                    ? (item.isActive
                    ? Colors.green
                    : Theme.of(context).colorScheme.onSurface)
                    : Colors.red,
              ),
            ),
          ),
        );
      },
    );
  }
}