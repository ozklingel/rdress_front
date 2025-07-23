import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:parkit_front/const/constants.dart';
import 'package:parkit_front/services/CacheHelper.dart';

class AllGroupsPage extends StatefulWidget {
  const AllGroupsPage({super.key});

  @override
  State<AllGroupsPage> createState() => _AllGroupsPageState();
}

class _AllGroupsPageState extends State<AllGroupsPage> {
  List<Map<String, dynamic>> _groups = [];
  bool _loading = true;

  Future<void> fetchAllGroups() async {
    final res = await http.get(
      Uri.parse('${AppConfig.baseUrl}${AppConfig.users_groups}'),
    );
    if (res.statusCode == 200) {
      setState(() {
        _groups = List<Map<String, dynamic>>.from(json.decode(res.body));
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  Future<void> requestToJoin(String groupId, _userId) async {
    final res = await http.post(
      Uri.parse(
        '${AppConfig.baseUrl}${AppConfig.users_groups}/$groupId${AppConfig.join}?user_id=$_userId',
      ),
      //headers: {'Authorization': 'Bearer $token'},
    );
    final msg = res.statusCode == 200 ? 'בקשה נשלחה' : 'שגיאה';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void initState() {
    super.initState();
    fetchAllGroups();
  }

  @override
  Widget build(BuildContext context) {
    final _userId = CacheHelper.getUserId();

    return Scaffold(
      appBar: AppBar(title: const Text('כל הקבוצות')),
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
                      trailing: ElevatedButton(
                        onPressed: () => requestToJoin(group['id'], _userId),
                        child: const Text('הצטרף'),
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
