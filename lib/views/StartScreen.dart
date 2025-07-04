import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:parkit_front/CacheHelper.dart';
import 'package:parkit_front/const/constants.dart';
import 'package:parkit_front/services/userService.dart' as UserService;
import 'package:parkit_front/views/common/MyParkingPlacesScreen.dart';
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
  void initState() {
    super.initState();
    _userFuture = _loadUser();
  }

  Future<Map<String, dynamic>?> _loadUser() async {
    final userId = CacheHelper.getUserId();
    if (userId == null || userId.isEmpty) return null;
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.baseUrl}/users/$userId'),
      );
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      print('Error loading user: $e');
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(userProvider);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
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
                      style: TextStyle(color: Colors.white, fontSize: 24),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.local_parking),
                    title: Text('החניות שלי'),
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
                ],
              );
            },
          ),
        ),

        backgroundColor: Colors.grey[100],
        appBar: AppBar(title: const Text('פארקאיט'),        leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            },
          ), centerTitle: true),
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
              buildFriendlyButton(
                label: 'ניהול קבוצות',
                icon: Icons.group,
                onPressed:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => GroupManagementScreen(
                              onCreateGroup: () => _createUserGroup(user['id']),
                            ),
                      ),
                    ),
              ),
              buildFriendlyButton(
                label: 'התראות',
                icon: Icons.notifications,
                onPressed:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NotificationScreen(ownerId: user['id']),
                      ),
                    ),
              ),
              buildFriendlyButton(
                label: 'הצ\'אטים שלי',
                icon: Icons.chat,
                onPressed:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => ChatListScreen(currentUserId: user['id']),
                      ),
                    ),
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

  Future<void> _createUserGroup(String ownerId) async {
    final nameController = TextEditingController();
    await showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text('צור קבוצת משתמשים'),
            content: TextField(
              controller: nameController,
              decoration: const InputDecoration(hintText: 'שם הקבוצה'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('ביטול'),
              ),
              TextButton(
                onPressed: () async {
                  final name = nameController.text.trim();
                  if (name.isNotEmpty) {
                    final response = await UserService.createGroup(
                      name,
                      ownerId,
                    );
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          response ? 'הקבוצה נוצרה' : 'נכשל ביצירת קבוצה',
                        ),
                      ),
                    );
                  }
                },
                child: const Text('צור'),
              ),
            ],
          ),
    );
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
