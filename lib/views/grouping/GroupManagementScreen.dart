import 'package:flutter/material.dart';

class GroupManagementScreen extends StatelessWidget {
  final VoidCallback onCreateGroup;
  final VoidCallback onAddUserToGroup;

  const GroupManagementScreen({
    super.key,
    required this.onCreateGroup,
    required this.onAddUserToGroup,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('ניהול קבוצות')),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.group_add),
                label: const Text('צור קבוצת משתמשים'),
                onPressed: onCreateGroup,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('הוסף לקבוצה'),
                onPressed: onAddUserToGroup,
              ),
            ],
          ),
        ),
      ),
    );
  }
  
}
