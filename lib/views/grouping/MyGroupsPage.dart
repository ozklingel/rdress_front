import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:parkit_front/const/constants.dart';
import 'package:parkit_front/services/CacheHelper.dart';

import 'package:parkit_front/views/grouping/AddUserToGroupPage.dart';
import 'package:parkit_front/views/grouping/CreateGroupPage.dart';

class MyGroupsPage extends StatefulWidget {
  const MyGroupsPage({super.key});

  @override
  State<MyGroupsPage> createState() => _MyGroupsPageState();
}

class _MyGroupsPageState extends State<MyGroupsPage> {
  List<Map<String, dynamic>> _groups = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    fetchMyGroups();
  }

  Future<void> fetchMyGroups() async {
    try {
      final userId = CacheHelper.getUserId();
      print('${AppConfig.baseUrl}${AppConfig.users_groups}/$userId');
      final res = await http.get(
        Uri.parse('${AppConfig.baseUrl}${AppConfig.users_groups}/$userId'),
      );

      if (res.statusCode == 200) {
        setState(() {
          _groups = List<Map<String, dynamic>>.from(json.decode(res.body));
        });
      } else {
        // Handle error
        debugPrint('Failed to load groups: ${res.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching groups: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _createUserGroup(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateGroupPage(onGroupCreated: fetchMyGroups),
      ),
    );
  }

  void _addUserToGroup(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddUserToGroupPage(onGroupCreated: fetchMyGroups),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('הקבוצות שלי')),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.group_add),
                label: const Text('צור קבוצת משתמשים'),
                onPressed: () => _createUserGroup(context),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('הוסף לקבוצה'),
                onPressed: () => _addUserToGroup(context),
              ),

              const SizedBox(height: 20),
              _loading
                  ? const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  )
                  : _groups.isEmpty
                  ? const Expanded(
                    child: Center(child: Text('אין קבוצות להצגה')),
                  )
                  : Expanded(
                    child: ListView.builder(
                      itemCount: _groups.length,
                      itemBuilder: (context, index) {
                        final group = _groups[index];
                        final members =
                            (group['members'] as List<dynamic>?)?.join(', ') ??
                            'ללא משתמשים';
                        return Card(
                          margin: const EdgeInsets.all(12),
                          child: ListTile(
                            title: Text(group['name'] ?? 'ללא שם'),
                            subtitle: Text('משתמשים: $members'),
                          ),
                        );
                      },
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
