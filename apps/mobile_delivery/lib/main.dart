import 'package:flutter/material.dart';

import 'screens/delivery_confirmation_screen.dart';
import 'screens/earnings_screen.dart';
import 'screens/jobs_screen.dart';
import 'screens/login_screen.dart';
import 'screens/navigation_screen.dart';
import 'screens/online_status_screen.dart';

void main() {
  runApp(const FoodFlowDeliveryApp());
}

class FoodFlowDeliveryApp extends StatelessWidget {
  const FoodFlowDeliveryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FoodFlow Delivery',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
        useMaterial3: true,
      ),
      initialRoute: LoginScreen.routeName,
      routes: {
        LoginScreen.routeName: (_) => const LoginScreen(),
        DeliveryShell.routeName: (_) => const DeliveryShell(),
        NavigationScreen.routeName: (_) => const NavigationScreen(),
        DeliveryConfirmationScreen.routeName: (_) => const DeliveryConfirmationScreen(),
      },
    );
  }
}

class DeliveryShell extends StatefulWidget {
  const DeliveryShell({super.key});

  static const routeName = '/shell';

  @override
  State<DeliveryShell> createState() => _DeliveryShellState();
}

class _DeliveryShellState extends State<DeliveryShell> {
  int currentIndex = 0;

  final screens = const [
    OnlineStatusScreen(),
    JobsScreen(),
    EarningsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) => setState(() => currentIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.toggle_on_outlined), label: 'Status'),
          NavigationDestination(icon: Icon(Icons.local_shipping_outlined), label: 'Jobs'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Earnings'),
        ],
      ),
    );
  }
}

