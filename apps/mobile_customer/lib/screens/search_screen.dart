import 'package:flutter/material.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  static const routeName = '/search';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(decoration: InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Burgers, biryani, pizza...')),
            SizedBox(height: 16),
            ListTile(title: Text('Trending: biryani')),
            ListTile(title: Text('Trending: pizza')),
            ListTile(title: Text('Trending: wraps')),
          ],
        ),
      ),
    );
  }
}

