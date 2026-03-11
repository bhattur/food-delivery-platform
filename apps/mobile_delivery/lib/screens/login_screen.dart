import 'package:flutter/material.dart';

import '../main.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  static const routeName = '/';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Partner Login')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const TextField(decoration: InputDecoration(labelText: 'Phone number')),
            const SizedBox(height: 16),
            const TextField(decoration: InputDecoration(labelText: 'OTP')),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.pushReplacementNamed(context, DeliveryShell.routeName),
              child: const Text('Go Online'),
            ),
          ],
        ),
      ),
    );
  }
}

