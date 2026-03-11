import 'dart:convert';

import 'package:http/http.dart' as http;

import '../app_session.dart';
import '../models.dart';

class LoginResult {
  const LoginResult({
    required this.accessToken,
    required this.user,
  });

  final String accessToken;
  final SessionUser user;
}

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  String get _baseUrl {
    final host = Uri.base.host.isEmpty ? 'localhost' : Uri.base.host;
    return 'http://$host:4000';
  }

  Future<LoginResult> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/api/v1/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    final payload = _decode(response);
    if (response.statusCode >= 400) {
      throw ApiException(payload['message'] as String? ?? 'Login failed');
    }

    final userJson = payload['user'] as Map<String, dynamic>;
    return LoginResult(
      accessToken: payload['accessToken'] as String,
      user: SessionUser(
        id: userJson['id'] as String,
        role: userJson['role'] as String,
        fullName: userJson['fullName'] as String,
        email: email,
      ),
    );
  }

  Future<List<RestaurantSummary>> fetchRestaurants() async {
    final response = await _client.get(Uri.parse('$_baseUrl/api/v1/restaurants'));
    final payload = _decode(response);
    final data = (payload['data'] as List<dynamic>? ?? const [])
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
    return data.map(RestaurantSummary.fromJson).toList();
  }

  Future<List<MenuItemModel>> fetchMenu(String restaurantId) async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/api/v1/menu?restaurantId=$restaurantId'),
    );
    final payload = _decode(response);
    final data = (payload['data'] as List<dynamic>? ?? const [])
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
    return data.map(MenuItemModel.fromJson).toList();
  }

  Future<List<AddressModel>> fetchAddresses(String token) async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/api/v1/addresses'),
      headers: {'Authorization': 'Bearer $token'},
    );
    final payload = _decode(response);
    final data = (payload['data'] as List<dynamic>? ?? const [])
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
    return data.map(AddressModel.fromJson).toList();
  }

  Future<String> createDemoOrder({
    required String token,
    required String restaurantId,
    required String addressId,
    required String menuItemId,
  }) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/api/v1/orders'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'restaurantId': restaurantId,
        'addressId': addressId,
        'items': [
          {'menuItemId': menuItemId, 'quantity': 1}
        ],
        'paymentProvider': 'sandbox'
      }),
    );

    final payload = _decode(response);
    if (response.statusCode >= 400) {
      throw ApiException(payload['message'] as String? ?? 'Order creation failed');
    }

    return (payload['data'] as Map<String, dynamic>)['id'] as String;
  }

  Future<void> capturePayment({
    required String token,
    required String orderId,
  }) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/api/v1/payments/$orderId/capture'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({}),
    );

    final payload = _decode(response);
    if (response.statusCode >= 400) {
      throw ApiException(payload['message'] as String? ?? 'Payment capture failed');
    }
  }

  Future<List<OrderSummary>> fetchOrders(String token) async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/api/v1/orders'),
      headers: {'Authorization': 'Bearer $token'},
    );

    final payload = _decode(response);
    final data = (payload['data'] as List<dynamic>? ?? const [])
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
    return data.map(OrderSummary.fromJson).toList();
  }

  Future<OrderDetails> fetchOrderDetails({
    required String token,
    required String orderId,
  }) async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/api/v1/orders/$orderId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    final payload = _decode(response);
    if (response.statusCode >= 400) {
      throw ApiException(payload['message'] as String? ?? 'Order lookup failed');
    }

    return OrderDetails.fromJson(payload['data'] as Map<String, dynamic>);
  }

  Map<String, dynamic> _decode(http.Response response) {
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    throw const ApiException('Invalid server response');
  }
}

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
