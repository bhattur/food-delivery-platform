import 'package:flutter/material.dart';

class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Earnings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Card(child: ListTile(title: Text('Today'), trailing: Text('INR 742'))),
          Card(child: ListTile(title: Text('This week'), trailing: Text('INR 4,981'))),
          Card(child: ListTile(title: Text('Incentives'), trailing: Text('INR 620'))),
        ],
      ),
    );
  }
}
