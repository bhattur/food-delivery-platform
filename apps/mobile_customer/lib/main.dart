import 'package:flutter/material.dart';

import 'app_session.dart';
import 'screens/auth_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/home_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/order_history_screen.dart';
import 'screens/order_tracking_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/restaurant_details_screen.dart';
import 'screens/search_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/support_screen.dart';

void main() {
  runApp(const FoodFlowCustomerApp());
}

class FoodFlowCustomerApp extends StatefulWidget {
  const FoodFlowCustomerApp({super.key});

  @override
  State<FoodFlowCustomerApp> createState() => _FoodFlowCustomerAppState();
}

class _FoodFlowCustomerAppState extends State<FoodFlowCustomerApp> {
  final AppSession _session = AppSession();

  @override
  Widget build(BuildContext context) {
    return SessionScope(
      session: _session,
      child: MaterialApp(
        title: 'FoodFlow Customer',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE85D04)),
          scaffoldBackgroundColor: const Color(0xFFFFF8F2),
          useMaterial3: true,
        ),
        initialRoute: SplashScreen.routeName,
        routes: {
          SplashScreen.routeName: (_) => const SplashScreen(),
          OnboardingScreen.routeName: (_) => const OnboardingScreen(),
          AuthScreen.routeName: (_) => const AuthScreen(),
          CustomerShell.routeName: (_) => const CustomerShell(),
          RestaurantDetailsScreen.routeName: (_) => const RestaurantDetailsScreen(),
          SearchScreen.routeName: (_) => const SearchScreen(),
          CartScreen.routeName: (_) => const CartScreen(),
          CheckoutScreen.routeName: (_) => const CheckoutScreen(),
          OrderTrackingScreen.routeName: (_) => const OrderTrackingScreen(),
          SupportScreen.routeName: (_) => const SupportScreen(),
        },
      ),
    );
  }
}

class CustomerShell extends StatefulWidget {
  const CustomerShell({super.key});

  static const routeName = '/shell';

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  int currentIndex = 0;

  final screens = const [
    HomeScreen(),
    OrderHistoryScreen(),
    NotificationsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (value) => setState(() => currentIndex = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.notifications_none), label: 'Alerts'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
