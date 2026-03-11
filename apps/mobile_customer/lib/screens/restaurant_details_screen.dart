import 'package:flutter/material.dart';

import '../app_session.dart';
import '../models.dart';
import '../services/api_service.dart';
import 'order_tracking_screen.dart';

class RestaurantDetailsScreen extends StatefulWidget {
  const RestaurantDetailsScreen({
    super.key,
    this.restaurantId,
    this.restaurantName = 'Restaurant',
  });

  static const routeName = '/restaurant';

  final String? restaurantId;
  final String restaurantName;

  @override
  State<RestaurantDetailsScreen> createState() => _RestaurantDetailsScreenState();
}

class _RestaurantDetailsScreenState extends State<RestaurantDetailsScreen> {
  final ApiService _api = ApiService();
  bool _creatingOrder = false;
  String? _orderError;

  Future<void> _placeDemoOrder(MenuItemModel item) async {
    final session = SessionScope.of(context);
    if (!session.isAuthenticated || session.accessToken == null || widget.restaurantId == null) {
      setState(() => _orderError = 'Please sign in before placing an order.');
      return;
    }

    setState(() {
      _creatingOrder = true;
      _orderError = null;
    });

    try {
      final addresses = await _api.fetchAddresses(session.accessToken!);
      if (addresses.isEmpty) {
        throw const ApiException('No saved address found for this account.');
      }

      final orderId = await _api.createDemoOrder(
        token: session.accessToken!,
        restaurantId: widget.restaurantId!,
        addressId: addresses.first.id,
        menuItemId: item.id,
      );

      await _api.capturePayment(
        token: session.accessToken!,
        orderId: orderId,
      );

      if (!mounted) {
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OrderTrackingScreen(orderId: orderId),
        ),
      );
    } on ApiException catch (error) {
      setState(() => _orderError = error.message);
    } catch (_) {
      setState(() => _orderError = 'Failed to create the demo order.');
    } finally {
      if (mounted) {
        setState(() => _creatingOrder = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.restaurantName)),
      body: widget.restaurantId == null
          ? const Center(child: Text('Select a restaurant from the home screen.'))
          : FutureBuilder<List<MenuItemModel>>(
              future: _api.fetchMenu(widget.restaurantId!),
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text('Unable to load menu: ${snapshot.error}'),
                    ),
                  );
                }

                final menu = snapshot.data ?? const <MenuItemModel>[];
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text('Menu', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    if (_orderError != null) ...[
                      Text(_orderError!, style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 12),
                    ],
                    for (final item in menu)
                      Card(
                        child: ListTile(
                          title: Text(item.name),
                          subtitle: Text(item.description.isEmpty ? item.category : item.description),
                          trailing: Text('INR ${item.price}'),
                          onTap: _creatingOrder ? null : () => _placeDemoOrder(item),
                        ),
                      )
                  ],
                );
              },
            ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          _creatingOrder
              ? 'Creating tracked demo order...'
              : 'Tap any menu item to place a tracked demo order.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
