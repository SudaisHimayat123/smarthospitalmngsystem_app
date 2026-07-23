import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../models/notification_model.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/common_widgets.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final notifications = provider.notifications;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Notifications',
        actions: [
          TextButton(
            onPressed: notifications.isEmpty ? null : () => provider.markAllRead(),
            child: const Text('Mark All Read'),
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
            : notifications.isEmpty
              ? const EmptyStateWidget(
                  icon: Icons.notifications_off_outlined,
                  title: 'No Notifications',
                  message: 'You have no new notifications.',
                )
              : ListView.separated(
                  itemCount: notifications.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final notif = notifications[index];
                return Dismissible(
                  key: Key(notif.id),
                  background: Container(
                    color: AppColors.error,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete_rounded, color: Colors.white),
                  ),
                  direction: DismissDirection.endToStart,
                  onDismissed: (direction) => provider.deleteNotification(notif.id),
                  child: Container(
                    color: notif.isRead ? Colors.transparent : AppColors.primaryContainer.withValues(alpha: 0.2),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingLg, vertical: AppSizes.paddingSm),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _getIconColor(notif.type).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(_getIcon(notif.type), color: _getIconColor(notif.type), size: 24),
                      ),
                      title: Text(
                        notif.title,
                        style: TextStyle(fontWeight: notif.isRead ? FontWeight.w500 : FontWeight.w700),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(notif.message),
                            const SizedBox(height: 4),
                            Text(
                              notif.formattedTime,
                              style: const TextStyle(fontSize: 11, color: AppColors.textTertiary),
                            ),
                          ],
                        ),
                      ),
                      onTap: () async {
                        final actionRoute = notif.actionRoute;
                        await provider.markRead(notif.id);
                        if (!context.mounted) return;
                        if (actionRoute != null) {
                          Navigator.pushNamed(context, actionRoute, arguments: notif.actionId);
                        }
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }

  IconData _getIcon(NotificationType type) {
    switch (type) {
      case NotificationType.appointment:
        return Icons.calendar_today_rounded;
      case NotificationType.prescription:
        return Icons.medication_rounded;
      case NotificationType.report:
        return Icons.description_rounded;
      case NotificationType.reminder:
        return Icons.alarm_rounded;
      case NotificationType.general:
        return Icons.notifications_rounded;
      case NotificationType.billing:
        return Icons.receipt_long_rounded;
      case NotificationType.system:
        return Icons.info_rounded;
      case NotificationType.promo:
        return Icons.local_offer_rounded;
    }
  }

  Color _getIconColor(NotificationType type) {
    switch (type) {
      case NotificationType.appointment:
        return AppColors.primary;
      case NotificationType.prescription:
        return AppColors.secondary;
      case NotificationType.report:
        return AppColors.info;
      case NotificationType.reminder:
        return AppColors.warning;
      case NotificationType.general:
        return AppColors.primary;
      case NotificationType.billing:
        return AppColors.success;
      case NotificationType.system:
        return AppColors.info;
      case NotificationType.promo:
        return AppColors.warning;
    }
  }
}
