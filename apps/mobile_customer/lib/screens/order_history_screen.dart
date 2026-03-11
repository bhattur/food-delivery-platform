import 'package:flutter/material.dart';

import '../app_session.dart';
import '../models.dart';
import '../services/api_service.dart';
import 'order_tracking_screen.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Order History')),
      body: FutureBuilder<List<OrderSummary>>(
        future: session.accessToken == null
            ? Future.value(const <OrderSummary>[])
            : ApiService().fetchOrders(session.accessToken!),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Unable to load orders: ${snapshot.error}'));
          }

          final orders = snapshot.data ?? const <OrderSummary>[];
          if (orders.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('No orders yet. Place a demo order from a restaurant to start live tracking.'),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final order in orders)
                Card(
                  child: ListTile(
                    title: Text(order.restaurantName),
                    subtitle: Text('${order.status} • INR ${order.total}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderTrackingScreen(orderId: order.id),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
