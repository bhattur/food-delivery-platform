import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../app_session.dart';
import '../models.dart';
import '../services/api_service.dart';
import '../services/google_maps_loader.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({
    super.key,
    this.orderId,
  });

  static const routeName = '/tracking';

  final String? orderId;

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  static const _mapsApiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');

  final ApiService _api = ApiService();
  io.Socket? _socket;
  OrderDetails? _order;
  bool _loading = true;
  bool _mapsReady = !kIsWeb;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bootstrap();
    });
  }

  @override
  void dispose() {
    _socket?.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    final session = SessionScope.of(context);
    final token = session.accessToken;
    final orderId = widget.orderId;
    if (token == null || orderId == null) {
      setState(() {
        _loading = false;
        _error = 'Open tracking from an order after signing in.';
      });
      return;
    }

    if (kIsWeb) {
      _mapsReady = await ensureGoogleMapsLoaded(_mapsApiKey);
    }

    try {
      final order = await _api.fetchOrderDetails(token: token, orderId: orderId);
      if (!mounted) {
        return;
      }

      setState(() {
        _order = order;
        _loading = false;
      });

      _connectSocket(orderId);
    } on ApiException catch (error) {
      setState(() {
        _loading = false;
        _error = error.message;
      });
    } catch (_) {
      setState(() {
        _loading = false;
        _error = 'Unable to load tracking details.';
      });
    }
  }

  void _connectSocket(String orderId) {
    final host = Uri.base.host.isEmpty ? 'localhost' : Uri.base.host;
    _socket = io.io(
      'http://$host:4000',
      io.OptionBuilder().setTransports(['websocket']).disableAutoConnect().build(),
    );

    _socket?.onConnect((_) {
      _socket?.emit('join-order', orderId);
    });

    _socket?.on('order:update', (payload) {
      if (!mounted || payload is! Map) {
        return;
      }

      final data = Map<String, dynamic>.from(payload);
      final lat = data['lat'];
      final lng = data['lng'];
      final status = data['status'] as String?;

      setState(() {
        if (_order == null) {
          return;
        }

        TrackingPoint? nextTracking = _order!.tracking;
        if (lat is num && lng is num) {
          nextTracking = TrackingPoint(
            lat: lat.toDouble(),
            lng: lng.toDouble(),
            updatedAt: DateTime.now().toIso8601String(),
          );
        }

        _order = _order!.copyWith(
          status: status,
          tracking: nextTracking,
        );
      });
    });

    _socket?.connect();
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    final tracking = order?.tracking;
    final hasMap = order != null &&
        tracking != null &&
        order.destinationLat != null &&
        order.destinationLng != null &&
        (!kIsWeb || _mapsReady);

    return Scaffold(
      appBar: AppBar(title: const Text('Track Order')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(_error!),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    SizedBox(
                      height: 260,
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: hasMap
                            ? GoogleMap(
                                initialCameraPosition: CameraPosition(
                                  target: LatLng(tracking.lat, tracking.lng),
                                  zoom: 14,
                                ),
                                markers: {
                                  Marker(
                                    markerId: const MarkerId('rider'),
                                    position: LatLng(tracking.lat, tracking.lng),
                                    infoWindow: const InfoWindow(title: 'Rider'),
                                  ),
                                  Marker(
                                    markerId: const MarkerId('destination'),
                                    position: LatLng(order.destinationLat!, order.destinationLng!),
                                    infoWindow: const InfoWindow(title: 'Drop-off'),
                                  ),
                                },
                                polylines: {
                                  Polyline(
                                    polylineId: const PolylineId('route'),
                                    points: [
                                      LatLng(tracking.lat, tracking.lng),
                                      LatLng(order.destinationLat!, order.destinationLng!),
                                    ],
                                    color: const Color(0xFFE85D04),
                                    width: 5,
                                  )
                                },
                                myLocationButtonEnabled: false,
                                zoomControlsEnabled: false,
                              )
                            : Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Text(
                                    kIsWeb && _mapsApiKey.isEmpty
                                        ? 'Google Maps API key is not configured for web. Rebuild with --dart-define=GOOGLE_MAPS_API_KEY=YOUR_KEY to render the live map.'
                                        : 'Waiting for live rider coordinates...',
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      title: Text(order?.restaurantName ?? 'Restaurant'),
                      subtitle: Text('Order ${order?.orderNumber ?? ''}'),
                    ),
                    ListTile(title: const Text('Status'), trailing: Text(order?.status ?? 'pending')),
                    ListTile(
                      title: const Text('Payment'),
                      trailing: Text(order?.paymentStatus ?? 'pending'),
                    ),
                    if (tracking != null)
                      ListTile(
                        title: const Text('Rider location'),
                        subtitle: Text(
                          '${tracking.lat.toStringAsFixed(4)}, ${tracking.lng.toStringAsFixed(4)}',
                        ),
                        trailing: const Icon(Icons.delivery_dining),
                      ),
                    const ListTile(
                      title: Text('Live tracking'),
                      subtitle: Text('Updates stream from /api/v1/orders/:id and Socket.IO order events.'),
                    ),
                  ],
                ),
    );
  }
}
