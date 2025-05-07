
// lib/views/start_screen.dart
import 'package:flutter/material.dart';
import '../views/FilterScreen.dart';
import '../views/PublishScreen.dart';

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Parking Finder')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PublishScreen()),
              ),
              child: const Text('Publish Parking'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FilterScreen()),
              ),
              child: const Text('Search Parking'),
            ),
          ],
        ),
      ),
    );
  }
}