import 'package:flutter/material.dart';

import '../models.dart';
import '../services/api_service.dart';
import 'restaurant_details_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Deliver to Home'),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, SearchScreen.routeName),
            icon: const Icon(Icons.search),
          )
        ],
      ),
      body: FutureBuilder<List<RestaurantSummary>>(
        future: ApiService().fetchRestaurants(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Unable to load restaurants: ${snapshot.error}'),
              ),
            );
          }

          final restaurants = snapshot.data ?? const <RestaurantSummary>[];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Top picks for lunch', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              for (final restaurant in restaurants)
                Card(
                  child: ListTile(
                    title: Text(restaurant.name),
                    subtitle: Text('${restaurant.cuisine} • ${restaurant.deliveryTime}'),
                    trailing: Text(restaurant.rating.toStringAsFixed(1)),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RestaurantDetailsScreen(
                          restaurantId: restaurant.id,
                          restaurantName: restaurant.name,
                        ),
                      ),
                    ),
                  ),
                )
            ],
          );
        },
      ),
    );
  }
}
