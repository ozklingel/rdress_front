import 'package:flutter/material.dart';
import 'package:parkit_front/models/NotificationItem.dart';
import 'package:parkit_front/services/NotificationService.dart';
import 'package:parkit_front/views/notification/NotificationDetailScreen.dart';

class NotificationScreen extends StatefulWidget {
  final String ownerId;

  const NotificationScreen({Key? key, required this.ownerId}) : super(key: key);

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late Future<List<NotificationItem>> _futureNotifications;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(        leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            },
          ),title: Text("הודעות")),
      body: FutureBuilder<List<NotificationItem>>(
        future: _futureNotifications,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("שגיאה: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("אין הודעות."));
          }
          final notifications = snapshot.data!;
          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final n = notifications[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(n.title),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(n.body),
                      const SizedBox(height: 5),
                      Text(
                        n.createdAt,
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => NotificationDetailScreen(
                              parkingPlaceId: n.parkingPlaceId ?? '',
                              title: n.title ?? '',
                              asker_id:n.caughtBy?? '',
                              userId: n.caughtBy ?? '',
                            ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
  
  @override
  void initState() {
    super.initState();
    _futureNotifications = NotificationService.fetchNotifications(
      widget.ownerId,
    );
  }

}
