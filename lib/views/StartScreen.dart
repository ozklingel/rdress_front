import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:parkit_front/services/userService.dart' as UserService;
import 'package:parkit_front/views/grouping/GroupManagementScreen.dart';
import 'package:parkit_front/views/chat/ChatListScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(title: const Text('Parkit'), centerTitle: true),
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
                          label: 'ניהול קבוצות',
                          icon: Icons.group,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => GroupManagementScreen(
                                      onCreateGroup:
                                          () => _createUserGroup(user.id),
                                      onAddUserToGroup: _addUserToGroup,
                                    ),
                              ),
                            );
                          },
                        ),
                        buildFriendlyButton(
                          label: 'התראות',
                          icon: Icons.notifications,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => NotificationScreen(ownerId: user.id),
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

  final TextEditingController groupSearchController = TextEditingController();
  List<Map<String, dynamic>> suggestions = [];
  bool showSuggestions = false;

  var selectedGroupId;

  List<Map<String, dynamic>> suggestions2 = [];

  Future<List<Map<String, dynamic>>> fetchGroupSuggestions(String query) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId');
    if (query.isEmpty) return [];
    final url = Uri.parse(
      'https://your.api.base.url/${userId}/groups?search=$query',
    );
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        // data is a list of groups with fields id, name (or username?), owner_id
        return data
            .map<Map<String, dynamic>>(
              (e) => {
                'id': e['id'],
                'name':
                    e['name'] ??
                    e['username'], // fallback if your API sends 'username'
                'owner_id': e['owner_id'],
              },
            )
            .toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Error fetching groups: $e');
      return [];
    }
  }

  void onChangedHandler(String value) async {
    final results = await fetchGroupSuggestions(value);
    setState(() {
      suggestions = results;
      showSuggestions = results.isNotEmpty;
    });
  }

  void selectSuggestion(Map<String, dynamic> suggestion) {
    groupSearchController.text = suggestion['name'];
    setState(() {
      showSuggestions = false;
    });
    // You can also keep track of selected group id here if you want
    print('Selected group id: ${suggestion['id']}');
    selectedGroupId = suggestion['id'];
  }

  Future<void> _addUserToGroup() async {
    TextEditingController userSearchController = TextEditingController();
    TextEditingController groupSearchController = TextEditingController();

    List<Map<String, dynamic>> userSuggestions = [];
    List<Map<String, dynamic>> groupSuggestions = [];

    Map<String, dynamic>? selectedUser;
    Map<String, dynamic>? selectedGroup;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            Future<void> fetchUserSuggestions(String input) async {
              if (input.length < 2) {
                setState(() => userSuggestions = []);
                return;
              }
              try {
                final results = await UserService.searchUsersByName(input);
                setState(() {
                  userSuggestions = results;
                });
              } catch (e) {
                print('Error fetching users: $e');
                setState(() => userSuggestions = []);
              }
            }

            Future<void> fetchGroupSuggestions(String input) async {
              if (selectedUser == null) {
                setState(() => groupSuggestions = []);
                return;
              }
              if (input.length < 1) {
                setState(() => groupSuggestions = []);
                return;
              }
              try {
                final results = await UserService.searchGroupsByName(input);
                setState(() {
                  groupSuggestions = results;
                });
              } catch (e) {
                print('Error fetching groups: $e');
                setState(() => groupSuggestions = []);
              }
            }

            return AlertDialog(
              title: const Text('הוסף משתמש לקבוצה'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // User search field
                  TextField(
                    controller: userSearchController,
                    decoration: const InputDecoration(
                      labelText: 'חפש משתמש לפי שם',
                    ),
                    onChanged: (val) {
                      selectedUser =
                          null; // reset selected user on input change
                      fetchUserSuggestions(val);
                      setState(
                        () => groupSuggestions = [],
                      ); // clear groups if user changes
                      groupSearchController.clear();
                    },
                  ),
                  if (userSuggestions.isNotEmpty)
                    Container(
                      height: 150,
                      margin: const EdgeInsets.only(top: 5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: ListView.builder(
                        itemCount: userSuggestions.length,
                        itemBuilder: (context, index) {
                          final user = userSuggestions[index];
                          return ListTile(
                            title: Text(user['username'] ?? 'Unknown'),
                            onTap: () {
                              setState(() {
                                selectedUser = user;
                                userSearchController.text =
                                    user['username'] ?? '';
                                userSuggestions = [];
                                // Clear group selections when user changes
                                selectedGroup = null;
                                groupSuggestions = [];
                                groupSearchController.clear();
                              });
                            },
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Group search field
                  TextField(
                    controller: groupSearchController,
                    decoration: InputDecoration(
                      labelText: 'חפש קבוצה לפי שם',
                      enabled: selectedUser != null,
                    ),
                    onChanged: (val) {
                      selectedGroup =
                          null; // reset selected group on input change
                      fetchGroupSuggestions(val);
                    },
                  ),
                  if (groupSuggestions.isNotEmpty)
                    Container(
                      height: 150,
                      margin: const EdgeInsets.only(top: 5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: ListView.builder(
                        itemCount: groupSuggestions.length,
                        itemBuilder: (context, index) {
                          final group = groupSuggestions[index];
                          return ListTile(
                            title: Text(group['name'] ?? 'Unknown'),
                            onTap: () {
                              setState(() {
                                selectedGroup = group;
                                groupSearchController.text =
                                    group['name'] ?? '';
                                groupSuggestions = [];
                              });
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('ביטול'),
                ),
                TextButton(
                  onPressed: () async {
                    if (selectedUser == null || selectedGroup == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('בחר משתמש וקבוצה לפני ההוספה'),
                        ),
                      );
                      return;
                    }

                    final success = await UserService.addUserToGroup(
                      selectedGroup!['id'],
                      selectedUser!['id'],
                    );

                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success ? 'המשתמש נוסף לקבוצה' : 'נכשל בהוספת המשתמש',
                        ),
                      ),
                    );
                  },
                  child: const Text('הוסף'),
                ),
              ],
            );
          },
        );
      },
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
