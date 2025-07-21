import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:parkit_front/const/constants.dart';
import 'package:parkit_front/views/grouping/MyGroupsPage.dart';

class AddUserToGroupPage extends StatefulWidget {
  const AddUserToGroupPage({super.key});

  @override
  State<AddUserToGroupPage> createState() => _AddUserToGroupPageState();
}

class _AddUserToGroupPageState extends State<AddUserToGroupPage> {
  final _userSearchController = TextEditingController();
  final _groupSearchController = TextEditingController();

  List<Map<String, dynamic>> userSuggestions = [];
  List<Map<String, dynamic>> groupSuggestions = [];

  Map<String, dynamic>? selectedUser;
  Map<String, dynamic>? selectedGroup;

  bool _showGroupSuggestions = false;

  @override
  Widget build(BuildContext context) {
    // Assume you get current user id somehow, hardcoded here for example:
    final currentUserId = '91ffb5fc-907a-416d-bdc7-99dcd513ee14';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: const Text('הוספת משתמש לקבוצה'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // User search field
              TextField(
                controller: _userSearchController,
                decoration: const InputDecoration(labelText: 'חפש משתמש'),
                onChanged: (value) {
                  selectedUser = null;
                  selectedGroup = null;
                  groupSuggestions = [];
                  _showGroupSuggestions = false;
                  fetchUserSuggestions(value);
                  _groupSearchController.clear();
                  setState(() {});
                },
              ),
              if (userSuggestions.isNotEmpty)
                SizedBox(
                  height: 150,
                  child: ListView.builder(
                    itemCount: userSuggestions.length,
                    itemBuilder: (context, index) {
                      final user = userSuggestions[index];
                      return ListTile(
                        title: Text(user['username']),
                        subtitle: Text(user['email']),
                        onTap: () {
                          setState(() {
                            selectedUser = user;
                            _userSearchController.text = user['username'];
                            userSuggestions = [];
                            // Clear previous group selection & suggestions
                            selectedGroup = null;
                            groupSuggestions = [];
                            _showGroupSuggestions = false;
                            _groupSearchController.clear();
                          });
                        },
                      );
                    },
                  ),
                ),
              const SizedBox(height: 20),

              // Group autocomplete field
              TextField(
                controller: _groupSearchController,
                textAlign: TextAlign.right,
                decoration: InputDecoration(
                  labelText: 'בחר קבוצה לפרסום (לא חובה)',
                  suffixIcon:
                      _showGroupSuggestions
                          ? IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              setState(() {
                                _groupSearchController.clear();
                                groupSuggestions.clear();
                                _showGroupSuggestions = false;
                                selectedGroup = null;
                              });
                            },
                          )
                          : null,
                ),
                enabled: selectedUser != null,
                onChanged: (val) {
                  if (selectedUser != null) {
                    fetchGroups(selectedUser!['id'], val);
                    setState(() {
                      selectedGroup = null;
                    });
                  }
                },
              ),
              if (_showGroupSuggestions)
                Container(
                  height: 150,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    color: Colors.white,
                  ),
                  child: ListView.builder(
                    itemCount: groupSuggestions.length,
                    itemBuilder: (context, index) {
                      final group = groupSuggestions[index];
                      return ListTile(
                        title: Text(group['name'], textAlign: TextAlign.right),
                        onTap: () {
                          setState(() {
                            _groupSearchController.text = group['name'];
                            selectedGroup = group;
                            _showGroupSuggestions = false;
                            groupSuggestions = [];
                          });
                        },
                      );
                    },
                  ),
                ),

              const SizedBox(height: 30),

              ElevatedButton.icon(
                icon: const Icon(Icons.check),
                label: const Text('הוסף לקבוצה'),
                onPressed:
                    selectedUser != null && selectedGroup != null
                        ? () => addUserToGroup(
                          selectedGroup!['id'],
                          selectedUser!['id'],
                        )
                        : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> fetchUserSuggestions(String query) async {
    if (query.length < 2) {
      setState(() => userSuggestions = []);
      return;
    }

    try {
      final res = await http.get(
        Uri.parse('${AppConfig.baseUrl}${AppConfig.users_serach}$query'),
      );
      if (res.statusCode == 200) {
        setState(
          () =>
              userSuggestions = List<Map<String, dynamic>>.from(
                jsonDecode(res.body),
              ),
        );
      }
    } catch (e) {
      print('Error fetching users: $e');
    }
  }

  Future<void> fetchGroups(String userId, String search) async {
    if (search.length < 2) {
      setState(() {
        groupSuggestions = [];
        _showGroupSuggestions = false;
      });
      return;
    }

    try {
      final res = await http.get(
        Uri.parse(
          '${AppConfig.baseUrl}${AppConfig.users}$userId/groups?search=$search',
        ),
      );
      if (res.statusCode == 200) {
        final groups = List<Map<String, dynamic>>.from(jsonDecode(res.body));
        setState(() {
          groupSuggestions = groups;
          _showGroupSuggestions = groups.isNotEmpty;
        });
      }
    } catch (e) {
      print('Error fetching groups: $e');
      setState(() {
        groupSuggestions = [];
        _showGroupSuggestions = false;
      });
    }
  }

  Future<void> addUserToGroup(String groupId, String userId) async {
    try {
      final res = await http.post(
        Uri.parse('${AppConfig.baseUrl}${AppConfig.users}$groupId/add-member'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': userId}),
      );

      final success = res.statusCode == 200;

      if (success) {
        showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text('הצלחה'),
                content: const Text('המשתמש נוסף לקבוצה בהצלחה!'),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => MyGroupsPage()),
                      );
                      // Optionally clear selected user/group or reset form here if you want
                    },
                    child: const Text('אישור'),
                  ),
                ],
              ),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('שגיאה בהוספה')));
      }
    } catch (e) {
      print('Error adding user to group: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('שגיאה ברשת')));
    }
  }

  @override
  void dispose() {
    _userSearchController.dispose();
    _groupSearchController.dispose();
    super.dispose();
  }
}
