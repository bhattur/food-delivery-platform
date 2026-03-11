import 'package:flutter/material.dart';

import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  static const routeName = '/cart';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(title: Text('Butter Chicken Bowl'), trailing: Text('INR 349')),
            ListTile(title: Text('Paneer Tikka Wrap'), trailing: Text('INR 229')),
            Divider(),
            ListTile(title: Text('Subtotal'), trailing: Text('INR 578')),
            ListTile(title: Text('Delivery'), trailing: Text('INR 39')),
            ListTile(title: Text('Total'), trailing: Text('INR 617')),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: () => Navigator.pushNamed(context, CheckoutScreen.routeName),
          child: const Text('Proceed to Checkout'),
        ),
      ),
    );
  }
}

