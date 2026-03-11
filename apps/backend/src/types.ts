export type UserRole = "customer" | "restaurant" | "delivery_partner" | "admin";

export interface Restaurant {
  id: string;
  name: string;
  cuisine: string;
  rating: number;
  deliveryTime: string;
  deliveryFee: number;
  imageUrl: string;
  isOpen: boolean;
}

export interface MenuItem {
  id: string;
  restaurantId: string;
  name: string;
  description: string;
  price: number;
  category: string;
  isVeg: boolean;
}

export interface Order {
  id: string;
  customerName: string;
  restaurantId: string;
  restaurantName: string;
  deliveryPartnerName: string | null;
  status:
    | "pending"
    | "accepted"
    | "preparing"
    | "ready_for_pickup"
    | "on_the_way"
    | "delivered";
  total: number;
  etaMinutes: number;
  items: Array<{ name: string; quantity: number }>;
}

export interface DashboardStats {
  activeUsers: number;
  activeRestaurants: number;
  onlinePartners: number;
  todaysOrders: number;
  grossRevenue: number;
  avgDeliveryTime: number;
}

