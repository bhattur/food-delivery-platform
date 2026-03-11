import 'package:flutter/material.dart';

class OnlineStatusScreen extends StatelessWidget {
  const OnlineStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Availability')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SwitchListTile(value: true, onChanged: null, title: Text('Online')),
          Card(child: ListTile(title: Text('Current zone'), subtitle: Text('Central Bengaluru'))),
          Card(child: ListTile(title: Text('Completed today'), subtitle: Text('7 deliveries'))),
        ],
      ),
    );
  }
}

