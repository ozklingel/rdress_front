import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:parkit_front/services/CacheHelper.dart';
import 'package:parkit_front/const/constants.dart';
import 'package:parkit_front/views/grouping/MyParkingPlacesScreen.dart';
import 'package:parkit_front/views/grouping/GroupManagementScreen.dart';
import 'package:parkit_front/views/chat/ChatListScreen.dart';
import 'package:parkit_front/services/userService.dart';
import 'search/FilterScreen.dart';
import 'publish/PublishScreen.dart';
import 'auth/SignInPage.dart';
import 'auth/SignUpPage.dart';
import 'package:parkit_front/views/notification/NotificationsScreen.dart';

class StartScreen extends ConsumerStatefulWidget {
  const StartScreen({super.key});

  @override
  ConsumerState<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends ConsumerState<StartScreen> {
  late Future<Map<String, dynamic>?> _userFuture;

  @override
  Widget build(BuildContext context) {
    ref.watch(userProvider);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('פארקאיט')),
        drawer: Drawer(
          child: FutureBuilder(
            future: _userFuture,
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SizedBox.shrink();
              final user = snapshot.data!;
              return ListView(
                children: [
                  DrawerHeader(
                    decoration: BoxDecoration(color: Colors.blue),
                    child: Text(
                      'שלום, ${user['username']}',
                      style: const TextStyle(color: Colors.white, fontSize: 24),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.local_parking),
                    title: const Text('החניות שלי'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => MyParkingPlacesScreen(ownerId: user['id']),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.group),
                    title: const Text('ניהול קבוצות'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => GroupManagementScreen(),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.notifications),
                    title: const Text('התראות'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => NotificationScreen(ownerId: user['id']),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.chat),
                    title: const Text('הצ\'אטים שלי'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => ChatListScreen(currentUserId: user['id']),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: const Text('התנתק'),
                    textColor: Colors.red,
                    iconColor: Colors.red,
                    onTap: _logout,
                  ),
                  unregister(),
                ],
              );
            },
          ),
        ),
        backgroundColor: Colors.grey[100],
        body: Center(
          child: FutureBuilder(
            future: _userFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const CircularProgressIndicator();
              }
              if (!snapshot.hasData || snapshot.data == null) {
                return _buildGuestView();
              }
              final user = snapshot.data!;
              return _buildLoggedInView(user);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildGuestView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('שלום אורח!', style: TextStyle(fontSize: 24)),
        const SizedBox(height: 30),
        buildFriendlyButton(
          label: 'התחברות',
          icon: Icons.login,
          onPressed:
              () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SignInPage()),
              ),
        ),
        buildFriendlyButton(
          label: 'הרשמה',
          icon: Icons.person_add,
          onPressed:
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SignUpPage()),
              ),
        ),
      ],
    );
  }

  @override
  void initState() {
    super.initState();
    _userFuture = _loadUser();
  }

  Future<Map<String, dynamic>?> _loadUser() async {
    final userId = CacheHelper.getUserId();
    if (userId == null || userId.isEmpty) return null;
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.baseUrl}${AppConfig.users}$userId'),
      );
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      print('Error loading user: $e');
    }
    return null;
  }

  Widget _buildLoggedInView(Map<String, dynamic> user) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'שלום, ${user['username']} 👋',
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
                onPressed:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PublishScreen()),
                    ),
              ),
              buildFriendlyButton(
                label: 'חפש חניה',
                icon: Icons.search,
                onPressed:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FilterScreen()),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _logout() async {
    await CacheHelper.clearCache();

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

  unregister() {
    return ListTile(
      leading: const Icon(Icons.person_remove, color: Colors.red),
      title: const Text(
        'ביטול הרשמה',
        style: TextStyle(color: Colors.red),
        textDirection: TextDirection.rtl,
      ),
      onTap: () async {
        final confirmed = await showDialog<bool>(
          context: context,
          builder:
              (_) => AlertDialog(
                title: const Text('אישור'),
                content: const Text(
                  'האם אתה בטוח שברצונך לבטל את ההרשמה? פעולה זו אינה ניתנת לשחזור.',
                ),
                actions: [
                  TextButton(
                    child: const Text('בטל'),
                    onPressed: () => Navigator.pop(context, false),
                  ),
                  TextButton(
                    child: const Text(
                      'מחק',
                      style: TextStyle(color: Colors.red),
                    ),
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ],
              ),
        );

        if (confirmed == true) {
          final userId = CacheHelper.getUserId();
          final response = await http.delete(
            Uri.parse('${AppConfig.baseUrl}${AppConfig.users}$userId'),
          );

          if (response.statusCode == 200) {
            await CacheHelper.clearCache();
            if (context.mounted) {
              Navigator.pop(context); // Close drawer
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('ההרשמה בוטלה בהצלחה')),
              );
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const StartScreen()),
                (route) => false,
              );
            }
          } else {
            Navigator.pop(context); // Close drawer
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('שגיאה בביטול ההרשמה')),
            );
          }
        }
      },
    );
  }
}
