import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../service/notification_service.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List<PendingNotificationRequest> pendingNotifications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPendingNotifications();
  }

  // Fetch actual data from the Android System
  Future<void> _loadPendingNotifications() async {
    final List<PendingNotificationRequest> pending = await NotificationService()
        .flutterLocalNotificationsPlugin
        .pendingNotificationRequests();

    setState(() {
      pendingNotifications = pending;
      isLoading = false;
    });
  }

  // Helper to cancel a specific notification
  Future<void> _cancelNotification(int id) async {
    await NotificationService().cancelNotification(id);
    _loadPendingNotifications(); // Refresh list
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Notification cancelled")),
      );
    }
  }

  Future<void> _cancelAll() async {
    await NotificationService().flutterLocalNotificationsPlugin.cancelAll();
    _loadPendingNotifications();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("All notifications cleared")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Scheduled Alerts"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          if (pendingNotifications.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: "Clear All",
              onPressed: _cancelAll,
            ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : pendingNotifications.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: pendingNotifications.length,
        itemBuilder: (context, index) {
          final notification = pendingNotifications[index];
          return Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.alarm, color: Colors.teal),
              ),
              title: Text(
                notification.title ?? "No Title",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                notification.body ?? "No Body",
                style: TextStyle(color: Colors.grey.shade600),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.close_outlined, color: Colors.teal),
                onPressed: () => _cancelNotification(notification.id),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_paused_outlined,
              size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 15),
          Text(
            "No Scheduled Notifications",
            style: TextStyle(fontSize: 18, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}