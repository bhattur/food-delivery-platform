import 'package:flutter/material.dart';

class DeliveryConfirmationScreen extends StatelessWidget {
  const DeliveryConfirmationScreen({super.key});

  static const routeName = '/delivery-confirmation';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Proof of Delivery')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(title: Text('Order complete'), subtitle: Text('Collect OTP / signature / photo proof here.')),
          SizedBox(height: 12),
          OutlinedButton(onPressed: null, child: Text('Upload Photo')),
          SizedBox(height: 12),
          OutlinedButton(onPressed: null, child: Text('Enter OTP')),
        ],
      ),
    );
  }
}

