import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _empIdController = TextEditingController();
  final _oldPassController = TextEditingController();
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();
  bool _isLoading = false;

  void _handleReset() async {
    if (_newPassController.text != _confirmPassController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("New passwords do not match")));
      return;
    }
    setState(() => _isLoading = true);
    try {
      await Provider.of<ApiService>(context, listen: false).resetPassword(
        _empIdController.text,
        _oldPassController.text,
        _newPassController.text,
      );
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password updated! Please login."), backgroundColor: Colors.green));
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
    } finally {
      if(mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Reset Password")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(controller: _empIdController, decoration: const InputDecoration(labelText: "Employee ID", border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _oldPassController, decoration: const InputDecoration(labelText: "Old Password", border: OutlineInputBorder()), obscureText: true),
            const SizedBox(height: 12),
            TextField(controller: _newPassController, decoration: const InputDecoration(labelText: "New Password", border: OutlineInputBorder()), obscureText: true),
            const SizedBox(height: 12),
            TextField(controller: _confirmPassController, decoration: const InputDecoration(labelText: "Confirm New Password", border: OutlineInputBorder()), obscureText: true),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: Colors.blue, foregroundColor: Colors.white),
                onPressed: _isLoading ? null : _handleReset,
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Reset Password"),
              ),
            )
          ],
        ),
      ),
    );
  }
}