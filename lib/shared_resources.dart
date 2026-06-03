import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thesilo/data_services/categories/category_model.dart';
import 'package:thesilo/data_services/categories/category_repository.dart';
import 'package:thesilo/data_services/companies/company_model.dart';
import 'package:thesilo/data_services/companies/company_repository.dart';
import 'package:thesilo/data_services/company_settings/company_setting_model.dart';
import 'package:thesilo/data_services/company_settings/company_settings_repository.dart';
import 'package:thesilo/data_services/customers/customer_model.dart';
import 'package:thesilo/data_services/customers/customer_repository.dart';
import 'package:thesilo/data_services/inventory/inventory_model.dart';
import 'package:thesilo/data_services/inventory/inventoy_repository.dart';
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/data_services/locations/location_repository.dart';
import 'package:thesilo/data_services/notifications/app_notification_model.dart';
import 'package:thesilo/data_services/notifications/app_notification_repository.dart';
import 'package:thesilo/data_services/product_footprint/product_footprint_model.dart';
import 'package:thesilo/data_services/product_footprint/product_footprint_repository.dart';
import 'package:thesilo/data_services/product_sales/sale_header/sale_model.dart';
import 'package:thesilo/data_services/product_sales/sale_header/sale_repository.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/data_services/products/product_repository.dart';
import 'package:thesilo/data_services/purchases/purchase_model.dart';
import 'package:thesilo/data_services/purchases/purchase_repository.dart';
import 'package:thesilo/data_services/return_inward/return_inward_model.dart';
import 'package:thesilo/data_services/return_inward/return_inward_repository.dart';
import 'package:thesilo/data_services/return_outward/return_outward_model.dart';
import 'package:thesilo/data_services/return_outward/return_outward_repository.dart';
import 'package:thesilo/data_services/suppliers/supplier_model.dart';
import 'package:thesilo/data_services/suppliers/supplier_repository.dart';
import 'package:thesilo/data_services/transfers/transfer_models/pending_transfer_model.dart';
import 'package:thesilo/data_services/transfers/transfer_models/stock_transfer_model.dart';
import 'package:thesilo/data_services/transfers/transfer_repository.dart';
import 'package:thesilo/data_services/user_profiles/profile_model.dart';
import 'package:thesilo/data_services/user_profiles/profile_repository.dart';
import 'package:thesilo/data_services/user_settings/user_setting_model.dart';
import 'package:thesilo/data_services/user_settings/user_setting_repository.dart';
import 'package:thesilo/shared_notifiers.dart';

class SharedResources {
  static PackageInfo? packageInfo;

  static Location? managerLocation;
  static Map<String, dynamic>? appConfig;
  static UserProfile? managerProfile;
  static UserSettings? managerSettings;
  static Company? managerCompany;
  static CompanySetting? managerCompanySetting;
  static final supabaseClientProvider = Provider<SupabaseClient>((ref) {
    return Supabase.instance.client;
  });

  static final globalProcessingProvider = StateProvider<bool>((ref) => false);

  static final internetStatusProvider = StreamProvider<InternetStatus>((ref) {
    return InternetConnection().onStatusChange;
  });

  static final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
    return ProfileRepository(ref.read(supabaseClientProvider));
  });

  static final companyRepositoyProvider = Provider<CompanyRepository>((ref) {
    return CompanyRepository(ref.read(supabaseClientProvider));
  });

  static final locationRepositoryProvider = Provider<LocationRepository>((ref) {
    return LocationRepository(ref.read(supabaseClientProvider));
  });

  static final supplierRepositoryProvider = Provider<SupplierRepository>((ref) {
    return SupplierRepository(ref.read(supabaseClientProvider));
  });

  static final purchaseRepositoryProvider = Provider<PurchaseRepository>((ref) {
    return PurchaseRepository(ref.read(supabaseClientProvider));
  });

  static final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
    return SettingsRepository(ref.read(supabaseClientProvider));
  });

  static final profileSettingsRepositoryProvider =
      Provider<UserSettingsRepository>((ref) {
        return UserSettingsRepository(
          supabase: ref.read(supabaseClientProvider),
        );
      });

  static final salesRepositoryProvider = Provider<SalesRepository>((ref) {
    final supabase = ref.watch(SharedResources.supabaseClientProvider);
    return SalesRepository(supabase);
  });

  static final inventoryRepositoryProvider = Provider<InventoryRepository>((
    ref,
  ) {
    return InventoryRepository(ref.read(supabaseClientProvider));
  });

  static final productRepositoryProvider = Provider<ProductRepository>((ref) {
    return ProductRepository(supabase: ref.read(supabaseClientProvider));
  });

  static final notificationRepositoryProvider =
      Provider<NotificationRepository>((ref) {
        return NotificationRepository(ref.read(supabaseClientProvider));
      });

  static final footprintRepositoryProvider = Provider<FootprintRepository>((
    ref,
  ) {
    return FootprintRepository(supabase: ref.read(supabaseClientProvider));
  });

  static final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
    return CategoryRepository(ref.read(supabaseClientProvider));
  });

  static final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
    return CustomerRepository(ref.read(supabaseClientProvider));
  });

  static final transferRepositoryProvider = Provider<TransferRepository>((ref) {
    return TransferRepository(ref.read(supabaseClientProvider));
  });

  static final returnInwardRepositoryProvider =
      Provider<ReturnInwardRepository>((ref) {
        return ReturnInwardRepository(
          supabase: ref.read(supabaseClientProvider),
        );
      });

  static final returnOutwardRepositoryProvider =
      Provider<ReturnOutwardRepository>((ref) {
        return ReturnOutwardRepository(
          supabase: ref.read(supabaseClientProvider),
        );
      });

  static final transferNotifierProvider =
      AsyncNotifierProvider<PendingTransferNotifier, List<PendingTransfer>>(() {
        return PendingTransferNotifier();
      });

  static final transferBadgeProvider = StreamProvider<int>((ref) {
    return ref.watch(transferRepositoryProvider).watchBadgeCount();
  });

  static final threadActivityProvider = StateProvider<bool>((ref) => false);
  static final adminRoleProvider = StateProvider<bool>((ref) {
    final user = ref.read(supabaseClientProvider).auth.currentUser;
    if (user != null && user.appMetadata['role'] == 'ADMIN' ||
        user != null && user.appMetadata['role'] == 'SUPER_ADMIN') {
      return true;
    }
    return false;
  });
  static final superAdminRoleProvider = StateProvider<bool>((ref) {
    final user = ref.read(supabaseClientProvider).auth.currentUser;
    if (user != null && user.appMetadata['role'] == 'SUPER_ADMIN') {
      return true;
    }
    return false;
  });
  static final clerkRoleProvider = StateProvider<bool>((ref) {
    final user = ref.read(supabaseClientProvider).auth.currentUser;
    if (user != null && user.appMetadata['role'] == 'CLERK') {
      return true;
    }
    return false;
  });

  static final locationsNotifierProvider =
      AsyncNotifierProvider<LocationsNotifier, List<Location>>(() {
        return LocationsNotifier();
      });

  static final userNotifierProvider =
      AsyncNotifierProvider<UserNotifier, UserProfile?>(() {
        return UserNotifier();
      });

  static final employeesNotifierProvider =
      AsyncNotifierProvider<EmployeesNotifier, List<UserProfile>>(() {
        return EmployeesNotifier();
      });

  static final suppliersNotifierProvider =
      AsyncNotifierProvider<SuppliersNotifier, List<Supplier>>(() {
        return SuppliersNotifier();
      });

  static final purchasesNotifierProvider =
      AsyncNotifierProvider<PurchaseOrdersNotifier, List<PurchaseOrder>>(() {
        return PurchaseOrdersNotifier();
      });

  static final inventoryNotifierProvider =
      AsyncNotifierProvider<InventoryNotifier, List<InventoryItem>>(() {
        return InventoryNotifier();
      });

  static final productsNotifierProvider =
      AsyncNotifierProvider<ProductsNotifier, List<Product>>(() {
        return ProductsNotifier();
      });

  static final notificationNotifierProvider =
      AsyncNotifierProvider<NotificationsNotifier, List<AppNotification>>(() {
        return NotificationsNotifier();
      });

  static final productFootprintNotifierProvider =
      AsyncNotifierProvider.family<
        ProductFootprintNotifier,
        List<ProductFootprint>,
        String
      >(
        ProductFootprintNotifier.new, // Use the tear-off constructor
      );

  static final locationFootprintNotifierProvider =
      AsyncNotifierProvider<LocationFootprintNotifier, List<ProductFootprint>>(
        () {
          return LocationFootprintNotifier();
        },
      );

  static final companyFootprintNotifierProvider =
      AsyncNotifierProvider<CompanyFootprintNotifier, List<ProductFootprint>>(
        () {
          return CompanyFootprintNotifier();
        },
      );

  static final companySettingsNotifierProvider =
      AsyncNotifierProvider<CompanySettingsNotifier, CompanySetting?>(
        () => CompanySettingsNotifier(),
      );

  static final productCategoryNotifierProvider =
      AsyncNotifierProvider<ProductCategoryNotifier, List<ProductCategory>>(() {
        return ProductCategoryNotifier();
      });

  static final salesNotifierProvider =
      AsyncNotifierProvider<SalesNotifier, List<Sale>>(() {
        return SalesNotifier();
      });

  static final salesByLocationNotifierProvider =
      AsyncNotifierProvider<SalesByLocationNotifier, List<Sale>>(() {
        return SalesByLocationNotifier();
      });

  static final customerNotifierProvider =
      AsyncNotifierProvider<CustomerNotifier, List<Customer>>(() {
        return CustomerNotifier();
      });

  static final profilesNotifierProvider =
      AsyncNotifierProvider<ProfilesNotifier, List<UserProfile>>(() {
        return ProfilesNotifier();
      });

  static final userSettingsNotifierProvider =
      AsyncNotifierProvider<UserSettingsNotifier, UserSettings?>(() {
        return UserSettingsNotifier();
      });

  static final stockTransferNotifierProvider =
      AsyncNotifierProvider<StockTransfersNotifier, List<StockTransfer>>(() {
        return StockTransfersNotifier();
      });

  static final returnInwardNotifierProvider =
      AsyncNotifierProvider<ReturnInwardsNotifier, List<ReturnInward>>(() {
        return ReturnInwardsNotifier();
      });

  // 1. The Global Notifier Provider
  static final returnOutwardsNotifierProvider =
      AsyncNotifierProvider<ReturnOutwardsNotifier, List<ReturnOutward>>(
        () => ReturnOutwardsNotifier(),
      );

  // 2. A filtered provider for the current location (Lagos/Akwa Ibom)
  static final locationReturnOutwardsProvider =
      Provider<AsyncValue<List<ReturnOutward>>>((ref) {
        final allReturnsAsync = ref.watch(returnOutwardsNotifierProvider);
        final currentLocationId = SharedResources.managerLocation?.id;

        return allReturnsAsync.whenData((list) {
          if (currentLocationId == null) return list;
          return list.where((r) => r.locationId == currentLocationId).toList();
        });
      });

  // 3. Provider for Total Debit Value (Total money owed back from suppliers)
  static final totalDebitValueProvider = Provider<double>((ref) {
    final returns = ref.watch(returnOutwardsNotifierProvider).value ?? [];
    return returns.fold(0.0, (sum, item) => sum + item.totalDebitAmount);
  });

  // The ".family" allows you to pass an argument
  static final inventoryStreamProvider = StreamProvider.autoDispose
      .family<List<InventoryItem>, String?>((ref, locationId) async* {
        final repository = ref.watch(inventoryRepositoryProvider);
        final operatingUser = await ref.watch(
          SharedResources.userNotifierProvider.future,
        );

        if (operatingUser?.companyId == null) {
          yield [];
          return;
        }

        yield* repository.watchInventory(
          companyId: operatingUser!.companyId!,
          locationId: locationId, // Passed as an input
        );
      });

  static void invalidateRiverpodProviders(WidgetRef ref) {
    ref.invalidate(productsNotifierProvider);
    ref.invalidate(inventoryNotifierProvider);
    ref.invalidate(notificationNotifierProvider);
    ref.invalidate(productFootprintNotifierProvider);
    ref.invalidate(productCategoryNotifierProvider);
    ref.invalidate(salesNotifierProvider);
    ref.invalidate(salesByLocationNotifierProvider);
    ref.invalidate(customerNotifierProvider);
    ref.invalidate(profilesNotifierProvider);
    ref.invalidate(transferNotifierProvider);
    ref.invalidate(userNotifierProvider);
    ref.invalidate(adminRoleProvider);
    ref.invalidate(supabaseClientProvider);
  }
}

enum SubscriptionPlan {
  free('FREE'),
  basic('BASIC'),
  premium('PREMIUM'),
  enterprise('ENTERPRISE');

  const SubscriptionPlan(this.value);
  final String value;
}

enum TaxReturnFrequency {
  annual('ANNUAL'),
  quarterly('QUARTERLY'),
  monthly('MONTHLY');

  const TaxReturnFrequency(this.value);
  final String value;
}

enum AccountingMethod {
  cash('CASH'),
  accrual('ACCRUAL');

  const AccountingMethod(this.value);
  final String value;
}

enum InventoryManagementMethod {
  fifo('FIFO'),
  average('AVERAGE'),
  lifo('LIFO');

  const InventoryManagementMethod(this.value);
  final String value;
}

extension GlobalProcessingExtension on WidgetRef {
  /// Wraps a future and toggles the global processing state
  Future<void> runGlobalTask(Future<void> Function() task) async {
    // 1. Check if we are already busy
    if (read(SharedResources.globalProcessingProvider)) return;

    try {
      // 2. Turn on the lockdown
      read(SharedResources.globalProcessingProvider.notifier).state = true;
      await task();
    } finally {
      // 3. Turn off the lockdown regardless of success/fail
      read(SharedResources.globalProcessingProvider.notifier).state = false;
    }
  }
}
