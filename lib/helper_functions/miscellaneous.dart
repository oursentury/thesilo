import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thesilo/data_services/notifications/app_notification_model.dart';
import 'package:thesilo/shared_resources.dart';

class Miscellaneous {
  static String generateCompanyCode() {
    const chars =
        'ABCDEFGHIJKLMNPQRSTUVWXYZ123456789'; // Excludes confusing chars like O, 0, I, 1
    final random = Random.secure();

    // Helper function to generate a segment of a specific length
    String gen(int length) => String.fromCharCodes(
      Iterable.generate(
        length,
        (_) => chars.codeUnitAt(random.nextInt(chars.length)),
      ),
    );

    // Combine segments with dashes (4-4-4 pattern)
    return '${gen(4)}-${gen(4)}-${gen(4)}';
  }

  static const List<Currency> currencies = [
    Currency(code: 'USD', name: 'United States Dollar', symbol: '\$'),
    Currency(code: 'EUR', name: 'Euro', symbol: '€'),
    Currency(code: 'GBP', name: 'British Pound', symbol: '£'),
    Currency(code: 'JPY', name: 'Japanese Yen', symbol: '¥'),
    Currency(code: 'CAD', name: 'Canadian Dollar', symbol: 'CA\$'),
    Currency(code: 'AUD', name: 'Australian Dollar', symbol: 'A\$'),
    Currency(code: 'CHF', name: 'Swiss Franc', symbol: 'CHF'),
    Currency(code: 'CNY', name: 'Chinese Yuan', symbol: '元'),
    Currency(code: 'INR', name: 'Indian Rupee', symbol: '₹'),
    Currency(code: 'NGN', name: 'Nigerian Naira', symbol: '₦'),
    Currency(code: 'BRL', name: 'Brazilian Real', symbol: 'R\$'),
    Currency(code: 'ZAR', name: 'South African Rand', symbol: 'R'),
    Currency(code: 'MXN', name: 'Mexican Peso', symbol: 'Mex\$'),
    Currency(code: 'SGD', name: 'Singapore Dollar', symbol: 'S\$'),
    Currency(code: 'HKD', name: 'Hong Kong Dollar', symbol: 'HK\$'),
    Currency(code: 'AED', name: 'UAE Dirham', symbol: 'د.إ'),
  ];

  static String generateInvoiceNumber(InvoiceType type) {
    // 1. Map the transaction type to the required code
    // We use lowercase for the input but the code will be uppercase as per your format
    String typeCode = (type == InvoiceType.wholesale) ? 'WS' : 'RT';

    // 2. Get the current timestamp in seconds
    // .millisecondsSinceEpoch ~/ 1000 converts milliseconds to seconds
    int timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    // 3. Combine into the final format: INV-XX-123456789
    return 'INV-$typeCode-$timestamp';
  }

  static String generateTransferNumber() {

    // 2. Get the current timestamp in seconds
    // .millisecondsSinceEpoch ~/ 1000 converts milliseconds to seconds
    int timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    // 3. Combine into the final format: INV-XX-123456789
    return 'TRF-$timestamp';
  }

  static String generatePurchaseNumber() {

    // 2. Get the current timestamp in seconds
    // .millisecondsSinceEpoch ~/ 1000 converts milliseconds to seconds
    int timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    // 3. Combine into the final format: INV-XX-123456789
    return 'PO-$timestamp';
  }


  static String generateReturnNumber() {

    // 2. Get the current timestamp in seconds
    // .millisecondsSinceEpoch ~/ 1000 converts milliseconds to seconds
    int timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    // 3. Combine into the final format: INV-XX-123456789
    return 'RTN-$timestamp';
  }

  static RealtimeChannel listenToNotifications(
    BuildContext context,
    WidgetRef ref,
  ) {
    final supabase = ref.read(SharedResources.supabaseClientProvider);
    return supabase
        .channel('public:notifications') // The channel name
        .onPostgresChanges(
          event: PostgresChangeEvent.insert, // Only listen for new rows
          schema: 'api',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: supabase.auth.currentUser?.id, // Only for the logged-in user
          ),
          callback: (PostgresChangePayload payload) {
            // Convert the payload 'new' map into your Notification model
            final newNotif = AppNotification.fromJson(payload.newRecord);

            // Trigger the UI widget
            showNotification(context, newNotif, ref);
          },
        )
        .subscribe();
  }

  static Future<void> showNotification(
    BuildContext context,
    AppNotification notification,
    WidgetRef ref,
  ) async {
    context.mounted
        ? showFToast(
            context: context,
            title: Text(notification.title),
            description: Text(notification.message),
            duration: Duration(seconds: 50),
            onDismiss: () async {
              // Handle the dismissal event here
              // For example, mark the notification as read in the database
              await ref
                  .read(SharedResources.supabaseClientProvider)
                  .schema('api')
                  .from('notifications')
                  .update({'is_read': true})
                  .eq('id', notification.id);
            },
            suffixBuilder: (context, entry) => IntrinsicHeight(
              child: FButton(
                style: .delta(
                      contentStyle: .delta(
                            padding: .add(
                              .symmetric(
                                horizontal: 12,
                                vertical: 7.5,)
                            ),
                      )),
                onPress: entry.dismiss,
                child: const Text('Mark as Read'),
              ),
            ),
          )
        : null;
  }

  static Future<void> refreshSession() async {
    // This forces a refresh of the current session and updates app_metadata
    await Supabase.instance.client.auth.refreshSession();
  }

}

enum LocationType {
  warehouse('Warehouse'),
  branch('Branch');

  final String label;

  const LocationType(this.label);
}

enum LocationStatus {
  active('Active'),
  inactive('Inactive');

  final String label;

  const LocationStatus(this.label);
}

enum InvoiceType {
  wholesale('WHOLESALE'),
  retail('RETAIL');

  final String label;

  const InvoiceType(this.label);
}

enum InvoiceClass {
  proforma('PROFORMA'),
  suppliedOnCredit('SUPPLIED-ON-CREDIT'),
  paidNotSupplied('PAID[NOT-SUPPLIED]'),
  paidSupplied('PAID[SUPPLIED]');

  final String label;

  const InvoiceClass(this.label);
}

class Currency {
  final String code; // e.g., USD
  final String name; // e.g., United States Dollar
  final String symbol; // e.g., $

  const Currency({
    required this.code,
    required this.name,
    required this.symbol,
  });

  Map<String, dynamic> toMap() {
    return {'code': code, 'name': name, 'symbol': symbol};
  }
}


enum ItemStatus {
  notFaulty('NOT FAULTY'),
  faulty('FAULTY');

  final String label;

  const ItemStatus(this.label);
}

bool productionState = true;
