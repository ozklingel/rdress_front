import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:parkit_front/const/constants.dart';
import 'package:parkit_front/services/CacheHelper.dart';
import 'package:parkit_front/services/userService.dart' as UserService;
import 'package:parkit_front/views/grouping/AddUserToGroupPage.dart';

class CreateGroupPage extends StatefulWidget {
  final VoidCallback onGroupCreated;

  const CreateGroupPage({super.key, required this.onGroupCreated});

  @override
  State<CreateGroupPage> createState() => _CreateGroupPageState();
}

class _CreateGroupPageState extends State<CreateGroupPage> {
  final TextEditingController _nameController = TextEditingController();
  bool _loading = false;

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final userId = CacheHelper.getUserId();

    if (name.isEmpty || userId == null) return;

    setState(() => _loading = true);

    final success = await UserService.createGroup(name, userId);

    setState(() => _loading = false);

    if (success) {
      widget.onGroupCreated();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('הקבוצה נוצרה בהצלחה')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('נכשל ביצירת הקבוצה')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('צור קבוצת משתמשים')),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'שם הקבוצה',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _loading ? null : _submit,
                icon: const Icon(Icons.check),
                label: _loading
                    ? const CircularProgressIndicator()
                    : const Text('צור קבוצה'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
