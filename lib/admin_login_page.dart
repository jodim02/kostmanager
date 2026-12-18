import 'package:flutter/material.dart';
import 'forms.dart';

class AdminLoginPage extends StatelessWidget {
  const AdminLoginPage({
    super.key,
    required this.onLogin,
    required this.onBack,
  });

  final Future<void> Function(Map<String, dynamic>) onLogin;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f7fc),
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: onBack,
        ),
        title: const Text('KostManager'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.admin_panel_settings_outlined,
                        size: 64,
                        color: Color(0xff2563eb),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Login Administrator',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Akses khusus administrator KostManager',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 28),
                      EntryForm(
                        fields: ['identity', 'password'],
                        submit: 'Masuk sebagai Admin',
                        save: onLogin,
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: onBack,
                        child: const Text('Kembali ke Beranda'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}