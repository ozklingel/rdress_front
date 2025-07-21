import 'package:flutter/material.dart';
import 'package:parkit_front/views/grouping/AddUserToGroupPage.dart';
import 'package:parkit_front/views/grouping/AllGroupsPage.dart';
import 'package:parkit_front/views/grouping/MyGroupsPage.dart';
// TODO: Import the actual pages when created
// import 'MyGroupsPage.dart';
// import 'AllGroupsPage.dart';

class GroupManagementScreen extends StatelessWidget {
  final VoidCallback onCreateGroup;

  const GroupManagementScreen({super.key, required this.onCreateGroup});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('ניהול קבוצות'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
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
                onPressed: () => _navigateToAddUserToGroup(context),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.groups),
                label: const Text('הצג את הקבוצות שלי'),
                onPressed: () => _navigateToMyGroups(context),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.public),
                label: const Text('הצג את כל הקבוצות'),
                onPressed: () => _navigateToAllGroups(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToAddUserToGroup(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddUserToGroupPage()),
    );
  }

  void _navigateToMyGroups(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => MyGroupsPage()));
  }

  void _navigateToAllGroups(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => AllGroupsPage()));
  }
}
