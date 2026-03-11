import 'package:flutter/material.dart';

import 'delivery_confirmation_screen.dart';

class NavigationScreen extends StatelessWidget {
  const NavigationScreen({super.key});

  static const routeName = '/navigation';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Navigation')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SizedBox(height: 220, child: Card(child: Center(child: Text('Map / route placeholder')))),
          SizedBox(height: 16),
          ListTile(title: Text('Pickup'), subtitle: Text('Bombay Spice Kitchen')),
          ListTile(title: Text('Dropoff'), subtitle: Text('MG Road, Bengaluru')),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: () => Navigator.pushNamed(context, DeliveryConfirmationScreen.routeName),
          child: const Text('Confirm Delivered'),
        ),
      ),
    );
  }
}

