import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  final List<Map<String, dynamic>> notifications = const [
    {
      'title': 'Resume Viewed',
      'message': 'Your resume was viewed by Tech Corp',
      'time': '2 hours ago',
      'type': 'view',
      'read': false,
    },
    {
      'title': 'Profile Complete',
      'message': 'Complete your profile to get more views',
      'time': '1 day ago',
      'type': 'alert',
      'read': true,
    },
    {
      'title': 'New Feature',
      'message': 'Try our new AI resume builder',
      'time': '2 days ago',
      'type': 'feature',
      'read': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            onPressed: () {
              // Mark all as read
            },
          ),
        ],
      ),
      body: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notification = notifications[index];
          return Container(
            color: notification['read'] == false
                ? AppColors.primary.withValues(alpha: 0.05)
                : null,
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _getTypeColor(notification['type']).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getTypeIcon(notification['type']),
                  color: _getTypeColor(notification['type']),
                  size: 20,
                ),
              ),
              title: Text(
                notification['title'],
                style: TextStyle(
                  fontWeight: notification['read'] == false
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
              subtitle: Text(notification['message']),
              trailing: Text(
                notification['time'],
                style: const TextStyle(
                  fontSize: AppSizes.fontXS,
                  color: AppColors.textSecondary,
                ),
              ),
              onTap: () {
                // Handle notification tap
              },
            ),
          );
        },
      ),
    );
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'view':
        return Icons.visibility;
      case 'alert':
        return Icons.warning;
      case 'feature':
        return Icons.new_releases;
      default:
        return Icons.notifications;
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'view':
        return AppColors.primary;
      case 'alert':
        return AppColors.warning;
      case 'feature':
        return AppColors.success;
      default:
        return AppColors.accent;
    }
  }
}