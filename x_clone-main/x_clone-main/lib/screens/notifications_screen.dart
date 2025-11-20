import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notification_provider.dart';
import '../widgets/notification_item.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: provider.isLoading
              ? Center(child: CircularProgressIndicator())
              : provider.notifications.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.notifications_none,
                              size: 80, color: Colors.grey),
                          SizedBox(height: 16),
                          Text('No notifications yet',
                              style: TextStyle(fontSize: 18)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: provider.notifications.length,
                      itemBuilder: (context, i) =>
                          NotificationItem(
                            notification: provider.notifications[i],
                            onTap: () {
                              provider.markAsRead(provider.notifications[i].id);
                            },
                          ),
                    ),
        );
      },
    );
  }
}
