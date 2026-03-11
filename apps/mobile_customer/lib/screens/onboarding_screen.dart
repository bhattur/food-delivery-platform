import 'package:flutter/material.dart';

import 'auth_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  static const routeName = '/onboarding';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Meals that move at city speed',
                style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            const Text(
              'Discover top restaurants, track every delivery live, and reorder your favorites in seconds.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: () => Navigator.pushReplacementNamed(context, AuthScreen.routeName),
              child: const Text('Get Started'),
            )
          ],
        ),
      ),
    );
  }
}

