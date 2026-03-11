import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(title: Text('Order accepted'), subtitle: Text('Bombay Spice Kitchen started preparing your order.')),
          ListTile(title: Text('Courier nearby'), subtitle: Text('Amit will arrive in 12 minutes.')),
          ListTile(title: Text('Promo unlocked'), subtitle: Text('INR 100 off on your next order.')),
        ],
      ),
    );
  }
}

