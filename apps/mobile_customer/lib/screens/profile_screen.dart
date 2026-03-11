import 'package:flutter/material.dart';

import '../app_session.dart';
import 'support_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final user = session.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: Text(user?.fullName ?? 'Guest'),
            subtitle: Text(user?.email ?? 'customer@foodflow.test'),
          ),
          const ListTile(title: Text('Saved addresses'), subtitle: Text('Manage home, work, and recent places')),
          const ListTile(title: Text('Payment methods'), subtitle: Text('Cards, UPI, Apple Pay')),
          ListTile(
            title: const Text('Support'),
            subtitle: const Text('Help center and chat'),
            onTap: () => Navigator.pushNamed(context, SupportScreen.routeName),
          ),
          ListTile(
            title: const Text('Sign out'),
            subtitle: const Text('Return to the customer login screen'),
            onTap: () {
              session.signOut();
              Navigator.pushNamedAndRemoveUntil(context, '/auth', (_) => false);
            },
          ),
        ],
      ),
    );
  }
}
