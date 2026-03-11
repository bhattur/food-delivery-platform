class RestaurantSummary {
  const RestaurantSummary({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.description,
    required this.deliveryTime,
    required this.deliveryFee,
    required this.rating,
    required this.isOpen,
  });

  final String id;
  final String name;
  final String cuisine;
  final String description;
  final String deliveryTime;
  final int deliveryFee;
  final double rating;
  final bool isOpen;

  factory RestaurantSummary.fromJson(Map<String, dynamic> json) {
    return RestaurantSummary(
      id: json['id'] as String,
      name: json['name'] as String,
      cuisine: json['cuisine'] as String,
      description: json['description'] as String? ?? '',
      deliveryTime: json['delivery_time'] as String? ?? '',
      deliveryFee: (json['delivery_fee'] as num?)?.toInt() ?? 0,
      rating: double.tryParse('${json['rating']}') ?? 0,
      isOpen: json['is_open'] as bool? ?? false,
    );
  }
}

class MenuItemModel {
  const MenuItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.isVeg,
    required this.isAvailable,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final int price;
  final bool isVeg;
  final bool isAvailable;

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      price: (json['price'] as num?)?.toInt() ?? 0,
      isVeg: json['is_veg'] as bool? ?? false,
      isAvailable: json['is_available'] as bool? ?? false,
    );
  }
}

class AddressModel {
  const AddressModel({
    required this.id,
    required this.label,
    required this.lat,
    required this.lng,
  });

  final String id;
  final String label;
  final double? lat;
  final double? lng;

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] as String,
      label: json['label'] as String? ?? 'Address',
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
    );
  }
}

class OrderSummary {
  const OrderSummary({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.total,
    required this.restaurantName,
  });

  final String id;
  final String orderNumber;
  final String status;
  final int total;
  final String restaurantName;

  factory OrderSummary.fromJson(Map<String, dynamic> json) {
    return OrderSummary(
      id: json['id'] as String,
      orderNumber: json['order_number'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      total: (json['total'] as num?)?.toInt() ?? 0,
      restaurantName: json['restaurant_name'] as String? ?? 'Restaurant',
    );
  }
}

class TrackingPoint {
  const TrackingPoint({
    required this.lat,
    required this.lng,
    required this.updatedAt,
  });

  final double lat;
  final double lng;
  final String updatedAt;

  factory TrackingPoint.fromJson(Map<String, dynamic> json) {
    return TrackingPoint(
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      updatedAt: json['updatedAt'] as String? ?? '',
    );
  }
}

class OrderDetails {
  const OrderDetails({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.paymentStatus,
    required this.total,
    required this.restaurantName,
    required this.destinationLat,
    required this.destinationLng,
    required this.tracking,
  });

  final String id;
  final String orderNumber;
  final String status;
  final String paymentStatus;
  final int total;
  final String restaurantName;
  final double? destinationLat;
  final double? destinationLng;
  final TrackingPoint? tracking;

  OrderDetails copyWith({
    String? status,
    TrackingPoint? tracking,
  }) {
    return OrderDetails(
      id: id,
      orderNumber: orderNumber,
      status: status ?? this.status,
      paymentStatus: paymentStatus,
      total: total,
      restaurantName: restaurantName,
      destinationLat: destinationLat,
      destinationLng: destinationLng,
      tracking: tracking ?? this.tracking,
    );
  }

  factory OrderDetails.fromJson(Map<String, dynamic> json) {
    final trackingJson = json['tracking'];
    return OrderDetails(
      id: json['id'] as String,
      orderNumber: json['order_number'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      paymentStatus: json['payment_status'] as String? ?? 'pending',
      total: (json['total'] as num?)?.toInt() ?? 0,
      restaurantName: json['restaurant_name'] as String? ?? 'Restaurant',
      destinationLat: (json['destination_lat'] as num?)?.toDouble(),
      destinationLng: (json['destination_lng'] as num?)?.toDouble(),
      tracking: trackingJson is Map<String, dynamic> ? TrackingPoint.fromJson(trackingJson) : null,
    );
  }
}
