import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parkit_front/views/chat/ChatListScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:parkit_front/services/userService.dart';
import 'search/FilterScreen.dart';
import 'publish/PublishScreen.dart';
import 'auth/SignInPage.dart';
import 'auth/SignUpPage.dart';

class StartScreen extends ConsumerStatefulWidget {
  const StartScreen({super.key});

  @override
  ConsumerState<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends ConsumerState<StartScreen> {
  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
    await prefs.remove('userId');

    // Invalidate the userProvider so it no longer returns user data
    ref.invalidate(userProvider);

    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const StartScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Parking Finder')),
      body: Center(
        child: userAsync.when(
          data: (user) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Hello, ${user.username}!',
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PublishScreen()),
                    );
                  },
                  child: const Text('Publish Parking'),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FilterScreen()),
                    );
                  },
                  child: const Text('Search Parking'),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatListScreen(currentUserId: user.id),
                      ),
                    );
                  },
                  child: const Text('My Chats'),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _logout,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text('Log Out'),
                ),
              ],
            );
          },
          loading: () => const CircularProgressIndicator(),
          error: (err, stack) {
            print('userProvider error: $err');
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Hello, Guest!', style: TextStyle(fontSize: 24)),
                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const SignInPage()),
                    );
                  },
                  child: const Text('Sign In'),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SignUpPage()),
                    );
                  },
                  child: const Text('Sign Up'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
