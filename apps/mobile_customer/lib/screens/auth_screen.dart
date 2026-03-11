import 'package:flutter/material.dart';

import '../app_session.dart';
import '../main.dart';
import '../services/api_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  static const routeName = '/auth';

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController(text: 'customer@foodflow.test');
  final _passwordController = TextEditingController(text: 'Password@123');
  final _api = ApiService();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final result = await _api.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) {
        return;
      }

      SessionScope.of(context).signIn(
        token: result.accessToken,
        sessionUser: result.user,
      );
      Navigator.pushReplacementNamed(context, CustomerShell.routeName);
    } on ApiException catch (error) {
      setState(() => _error = error.message);
    } catch (_) {
      setState(() => _error = 'Unable to reach the server');
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login or Sign up')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            const SizedBox(height: 24),
            if (_error != null) ...[
              Text(_error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 12),
            ],
            FilledButton(
              onPressed: _submitting ? null : _login,
              child: Text(_submitting ? 'Signing in...' : 'Continue'),
            ),
            const SizedBox(height: 16),
            const ListTile(
              leading: Icon(Icons.sms_outlined),
              title: Text('Demo login'),
              subtitle: Text('This browser build signs in against the live backend demo account.'),
            )
          ],
        ),
      ),
    );
  }
}
