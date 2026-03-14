import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/models.dart';
import 'login_screen.dart';

class SubAdminDashboard extends StatefulWidget {
  const SubAdminDashboard({super.key});

  @override
  State<SubAdminDashboard> createState() => _SubAdminDashboardState();
}

class _SubAdminDashboardState extends State<SubAdminDashboard> {
  Future<List<AttendanceRecord>>? _weeklyFuture;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _weeklyFuture = Provider.of<ApiService>(context, listen: false).fetchWeeklyAttendance();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sub-Admin Panel'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Provider.of<ApiService>(context, listen: false).logout();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                icon: const Icon(Icons.calendar_today),
                label: const Text("Filter Date Range (Simulation)"),
                onPressed: () => _showDateRangeFilter(context),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(
                alignment: Alignment.centerLeft,
                child: Text("Recent Activity (Current Week)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))
            ),
          ),
          Expanded(
            child: FutureBuilder<List<AttendanceRecord>>(
              future: _weeklyFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("No attendance records found."));
                }

                final list = snapshot.data!;
                return ListView.separated(
                  separatorBuilder: (c, i) => const Divider(height: 1),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final item = list[index];
                    final isLogin = item.type.toLowerCase() == 'in';
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isLogin ? Colors.green[100] : Colors.red[100],
                        child: Icon(isLogin ? Icons.login : Icons.logout, color: isLogin ? Colors.green : Colors.red, size: 20),
                      ),
                      title: Text(item.name),
                      subtitle: Text("${item.empId} • ${item.timestamp}"),
                      trailing: Text(item.type.toUpperCase(), style: TextStyle(fontWeight: FontWeight.bold, color: isLogin ? Colors.green : Colors.red)),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showDateRangeFilter(BuildContext context) async {
    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null && mounted) {
      try {
        final api = Provider.of<ApiService>(context, listen: false);
        final from = DateFormat('yyyy-MM-dd').format(picked.start);
        final to = DateFormat('yyyy-MM-dd').format(picked.end);

        // In a real app, you would use 'path_provider' and 'csv' packages to save this file.
        // Here we just fetch to show connectivity.
        final data = await api.downloadAttendance(from, to);

        if(mounted) {
          showDialog(context: context, builder: (ctx) => AlertDialog(
            title: const Text("Data Fetched"),
            content: Text("Found ${data.length} records between $from and $to.\n\n(CSV Export would happen here)"),
            actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK"))],
          ));
        }
      } catch(e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }
}