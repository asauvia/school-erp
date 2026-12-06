import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';

class NotificationCenterPage extends StatelessWidget {
  const NotificationCenterPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts Center'),
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text('Mark all read', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: 4,
        itemBuilder: (context, idx) {
          return Card(
            child: ListTile(
              leading: const CircleAvatar(backgroundColor: AppColors.primaryLight, child: Icon(Icons.notifications, color: AppColors.primary)),
              title: Text('Notification Event $idx'),
              subtitle: const Text('Detailed system notification alert summary logs.'),
              trailing: const CircleAvatar(radius: 4, backgroundColor: AppColors.primary),
            ),
          );
        },
      ),
    );
  }
}
