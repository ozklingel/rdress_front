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
    ref.invalidate(userProvider);

    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const StartScreen()),
      );
    }
  }

  Widget buildFriendlyButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    Color color = Colors.blue,
    bool isDanger = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: SizedBox(
        width: double.infinity,
        height: 60,
        child: ElevatedButton.icon(
          icon: Icon(icon, size: 24),
          label: Text(label, style: const TextStyle(fontSize: 18)),
          style: ElevatedButton.styleFrom(
            backgroundColor: isDanger ? Colors.red : color,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 4,
            padding: const EdgeInsets.symmetric(horizontal: 20),
          ),
          onPressed: onPressed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(title: const Text('מחפש חניה'), centerTitle: true),
        body: Center(
          child: userAsync.when(
            data: (user) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'שלום, ${user.username} 👋',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 30),
                        buildFriendlyButton(
                          label: 'פרסם חניה',
                          icon: Icons.publish,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PublishScreen(),
                              ),
                            );
                          },
                        ),
                        buildFriendlyButton(
                          label: 'חפש חניה',
                          icon: Icons.search,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const FilterScreen(),
                              ),
                            );
                          },
                        ),
                        buildFriendlyButton(
                          label: 'הצ\'אטים שלי',
                          icon: Icons.chat,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) =>
                                        ChatListScreen(currentUserId: user.id),
                              ),
                            );
                          },
                        ),
                        buildFriendlyButton(
                          label: 'התנתק',
                          icon: Icons.logout,
                          isDanger: true,
                          onPressed: _logout,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
            loading: () => const CircularProgressIndicator(),
            error: (err, stack) {
              return Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('שלום אורח!', style: TextStyle(fontSize: 24)),
                    const SizedBox(height: 30),
                    buildFriendlyButton(
                      label: 'התחברות',
                      icon: Icons.login,
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const SignInPage()),
                        );
                      },
                    ),
                    buildFriendlyButton(
                      label: 'הרשמה',
                      icon: Icons.person_add,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SignUpPage()),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
