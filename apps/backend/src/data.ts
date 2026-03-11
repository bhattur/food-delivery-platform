import type { DashboardStats, MenuItem, Order, Restaurant } from "./types.js";

export const restaurants: Restaurant[] = [
  {
    id: "rest_1",
    name: "Bombay Spice Kitchen",
    cuisine: "Indian",
    rating: 4.7,
    deliveryTime: "25-35 min",
    deliveryFee: 39,
    imageUrl: "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4",
    isOpen: true
  },
  {
    id: "rest_2",
    name: "Napoli Slice Lab",
    cuisine: "Pizza",
    rating: 4.6,
    deliveryTime: "20-30 min",
    deliveryFee: 29,
    imageUrl: "https://images.unsplash.com/photo-1513104890138-7c749659a591",
    isOpen: true
  },
  {
    id: "rest_3",
    name: "Seoul Bowl House",
    cuisine: "Korean",
    rating: 4.5,
    deliveryTime: "30-40 min",
    deliveryFee: 49,
    imageUrl: "https://images.unsplash.com/photo-1552566626-52f8b828add9",
    isOpen: false
  }
];

export const menuItems: MenuItem[] = [
  {
    id: "menu_1",
    restaurantId: "rest_1",
    name: "Butter Chicken Bowl",
    description: "Creamy tomato gravy with basmati rice.",
    price: 349,
    category: "Mains",
    isVeg: false
  },
  {
    id: "menu_2",
    restaurantId: "rest_1",
    name: "Paneer Tikka Wrap",
    description: "Charred paneer, mint chutney, onions.",
    price: 229,
    category: "Wraps",
    isVeg: true
  },
  {
    id: "menu_3",
    restaurantId: "rest_2",
    name: "Truffle Mushroom Pizza",
    description: "Wood-fired pizza with mushroom cream.",
    price: 499,
    category: "Pizza",
    isVeg: true
  }
];

export const orders: Order[] = [
  {
    id: "ord_1001",
    customerName: "Ravi",
    restaurantId: "rest_1",
    restaurantName: "Bombay Spice Kitchen",
    deliveryPartnerName: "Amit",
    status: "on_the_way",
    total: 578,
    etaMinutes: 12,
    items: [
      { name: "Butter Chicken Bowl", quantity: 1 },
      { name: "Paneer Tikka Wrap", quantity: 1 }
    ]
  },
  {
    id: "ord_1002",
    customerName: "Priya",
    restaurantId: "rest_2",
    restaurantName: "Napoli Slice Lab",
    deliveryPartnerName: null,
    status: "preparing",
    total: 721,
    etaMinutes: 26,
    items: [{ name: "Truffle Mushroom Pizza", quantity: 1 }]
  }
];

export const dashboardStats: DashboardStats = {
  activeUsers: 1284,
  activeRestaurants: 83,
  onlinePartners: 41,
  todaysOrders: 362,
  grossRevenue: 218430,
  avgDeliveryTime: 28
};

