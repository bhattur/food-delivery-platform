import 'package:flutter/material.dart';

import 'order_tracking_screen.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  static const routeName = '/checkout';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(title: Text('Deliver to'), subtitle: Text('123 Residency Road, Bengaluru')),
            ListTile(title: Text('Payment'), subtitle: Text('Card ending 4242')),
            ListTile(title: Text('Instructions'), subtitle: Text('Leave at door')),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: () => Navigator.pushNamed(context, OrderTrackingScreen.routeName),
          child: const Text('Place Order'),
        ),
      ),
    );
  }
}

