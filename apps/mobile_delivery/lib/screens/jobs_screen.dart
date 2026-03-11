import 'package:flutter/material.dart';

import 'navigation_screen.dart';

class JobsScreen extends StatelessWidget {
  const JobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Available Jobs')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: const Text('Bombay Spice Kitchen → MG Road'),
              subtitle: const Text('INR 82 payout • 3.4 km'),
              trailing: FilledButton(
                onPressed: () => Navigator.pushNamed(context, NavigationScreen.routeName),
                child: const Text('Accept'),
              ),
            ),
          ),
          const Card(
            child: ListTile(
              title: Text('Napoli Slice Lab → Indiranagar'),
              subtitle: Text('INR 97 payout • 5.1 km'),
            ),
          ),
        ],
      ),
    );
  }
}

