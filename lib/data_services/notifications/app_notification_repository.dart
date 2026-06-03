import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thesilo/data_services/notifications/app_notification_model.dart';

class NotificationRepository {
  final SupabaseClient supabase;
  NotificationRepository(this.supabase);

  /// Fetch notifications for the current user
  Future<List<AppNotification>> getMyNotifications() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return [];

    final List<dynamic> data = await supabase
        .schema('api')
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return data.map((e) => AppNotification.fromJson(e)).toList();
  }

  /// Mark a notification as read
  Future<void> markAsRead(String notificationId) async {
    await supabase
        .schema('api')
        .from('notifications')
        .update({'is_read': true})
        .eq('id', notificationId);
  }

  /// Real-time stream for the notification bell icon
  Stream<int> watchUnreadCount() {
    return supabase
        .schema('api')
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('is_read', false)
        .map((data) => data.length);
  }
}
