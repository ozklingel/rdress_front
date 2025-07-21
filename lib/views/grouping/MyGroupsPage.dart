import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:parkit_front/const/constants.dart';

class MyGroupsPage extends StatefulWidget {
  const MyGroupsPage({super.key});

  @override
  State<MyGroupsPage> createState() => _MyGroupsPageState();
}

class _MyGroupsPageState extends State<MyGroupsPage> {
  List<Map<String, dynamic>> _groups = [];
  bool _loading = true;

  Future<void> fetchMyGroups() async {
    final res = await http.get(
      Uri.parse('${AppConfig.baseUrl}/users/groups'),
      //headers: {'Authorization': 'Bearer $token'},
    );

    if (res.statusCode == 200) {
      setState(() {
        _groups = List<Map<String, dynamic>>.from(json.decode(res.body));
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
      // Handle error
    }
  }

  @override
  void initState() {
    super.initState();
    fetchMyGroups();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('הקבוצות שלי')),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                itemCount: _groups.length,
                itemBuilder: (context, index) {
                  final group = _groups[index];
                  return Card(
                    margin: const EdgeInsets.all(12),
                    child: ListTile(
                      title: Text(group['name']),
                      subtitle: Text('משתמשים: ${group['members'].join(', ')}'),
                    ),
                  );
                },
              ),
    );
  }
}
