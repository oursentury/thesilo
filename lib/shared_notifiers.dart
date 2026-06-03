import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thesilo/data_services/categories/category_model.dart';
import 'package:thesilo/data_services/company_settings/company_setting_model.dart';
import 'package:thesilo/data_services/customers/customer_model.dart';
import 'package:thesilo/data_services/inventory/inventory_model.dart';
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/data_services/notifications/app_notification_model.dart';
import 'package:thesilo/data_services/product_footprint/product_footprint_model.dart';
import 'package:thesilo/data_services/product_sales/sale_header/sale_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/data_services/purchases/purchase_model.dart';
import 'package:thesilo/data_services/return_inward/return_inward_model.dart';
import 'package:thesilo/data_services/return_outward/return_outward_model.dart';
import 'package:thesilo/data_services/suppliers/supplier_model.dart';
import 'package:thesilo/data_services/transfers/transfer_models/pending_transfer_model.dart';
import 'package:thesilo/data_services/transfers/transfer_models/stock_transfer_model.dart';
import 'package:thesilo/data_services/user_profiles/profile_model.dart';
import 'package:thesilo/data_services/user_settings/user_setting_model.dart';
import 'package:thesilo/shared_resources.dart';

class CacheInvalidationService {
  static Timer? _cacheInvalidationTimer;
  static const Duration invalidationInterval = Duration(minutes: 2);
  static bool _userIsActive = false;

  static void setUserActive(bool active) {
    _userIsActive = active;
  }

  static void startAutoInvalidation(WidgetRef ref) {
    _cacheInvalidationTimer?.cancel();
    _cacheInvalidationTimer = Timer.periodic(invalidationInterval, (_) {
      if (!_userIsActive) {
        invalidateAllProviders(ref);
      }
    });
  }

  static void stopAutoInvalidation() {
    _cacheInvalidationTimer?.cancel();
    _cacheInvalidationTimer = null;
  }

  static void invalidateAllProviders(WidgetRef ref) {
    ref.invalidate(SharedResources.locationsNotifierProvider);
    // Don't invalidate userNotifierProvider - it cascades and breaks dependent providers
    // ref.invalidate(SharedResources.userNotifierProvider);
    ref.invalidate(SharedResources.employeesNotifierProvider);
    ref.invalidate(SharedResources.productsNotifierProvider);
    ref.invalidate(SharedResources.notificationNotifierProvider);
    ref.invalidate(SharedResources.companySettingsNotifierProvider);
    ref.invalidate(SharedResources.inventoryNotifierProvider);
    ref.invalidate(SharedResources.locationFootprintNotifierProvider);
    ref.invalidate(SharedResources.companyFootprintNotifierProvider);
    ref.invalidate(SharedResources.productCategoryNotifierProvider);
    ref.invalidate(SharedResources.salesNotifierProvider);
    ref.invalidate(SharedResources.salesByLocationNotifierProvider);
    ref.invalidate(SharedResources.customerNotifierProvider);
    ref.invalidate(SharedResources.transferNotifierProvider);
    ref.invalidate(SharedResources.profilesNotifierProvider);
    ref.invalidate(SharedResources.stockTransferNotifierProvider);
    ref.invalidate(SharedResources.returnInwardNotifierProvider);
    ref.invalidate(SharedResources.returnOutwardsNotifierProvider);
    ref.invalidate(SharedResources.purchasesNotifierProvider);
    ref.invalidate(SharedResources.suppliersNotifierProvider);
    ref.invalidate(SharedResources.userSettingsNotifierProvider);
  }

  static void invalidateOnAdd(WidgetRef ref) {
    invalidateAllProviders(ref);
  }
}

class LocationsNotifier extends AsyncNotifier<List<Location>> {
  @override
  Future<List<Location>> build() async {
    final user = ref
        .read(SharedResources.supabaseClientProvider)
        .auth
        .currentUser;
    // We try to get the current operator's company locations
    final companyId = await user?.appMetadata['company_id'];
    if (companyId == null) return [];

    return ref
        .read(SharedResources.locationRepositoryProvider)
        .getCompanyLocations(companyId);
  }

  Future<void> createLocation(Location newLocation) async {
    state = const AsyncLoading();
    await AsyncValue.guard(() async {
      await ref
          .read(SharedResources.locationRepositoryProvider)
          .createLocation(newLocation);
    });

    ref.invalidateSelf();
  }

  Future<void> assignManager(String locationId, String operatorId) async {
    state = const AsyncLoading();
    await AsyncValue.guard(() async {
      await ref
          .read(SharedResources.locationRepositoryProvider)
          .assignManager(locationId, operatorId);
    });

    ref.invalidateSelf();
  }

  Future<void> updateLocation(Location location) async {
    state = const AsyncLoading();
    await AsyncValue.guard(() async {
      await ref
          .read(SharedResources.locationRepositoryProvider)
          .updateLocation(location);
    });

    ref.invalidateSelf();
  }

  Future<void> deleteLocation(String locationId) async {
    state = const AsyncLoading();
    await AsyncValue.guard(() async {
      await ref
          .read(SharedResources.locationRepositoryProvider)
          .deleteLocation(locationId);
    });

    ref.invalidateSelf();
  }
}

class UserNotifier extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() async {
    // Automatically fetch the operator when the app starts
    return ref
        .read(SharedResources.profileRepositoryProvider)
        .getCurrentProfile();
  }

  Future<void> updateProfile(UserProfile updatedUser) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref
          .read(SharedResources.profileRepositoryProvider)
          .updateProfile(profile: updatedUser);
      return updatedUser;
    });
  }

  // Refresh the operator data (useful after a logout/login)
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(SharedResources.profileRepositoryProvider)
          .getCurrentProfile()!,
    );
  }
}

class EmployeesNotifier extends AsyncNotifier<List<UserProfile>> {
  @override
  Future<List<UserProfile>> build() async {
    final operatingUser = await ref.watch(
      SharedResources.userNotifierProvider.future,
    );
    if (operatingUser == null) return [];

    return await ref
        .read(SharedResources.profileRepositoryProvider)
        .getCompanyEmployees(companyId: operatingUser.companyId!);
  }
}

class ProductsNotifier extends AsyncNotifier<List<Product>> {
  @override
  Future<List<Product>> build() async {
    final operatingUser = await ref.watch(
      SharedResources.userNotifierProvider.future,
    );
    if (operatingUser == null) return [];

    return await ref
        .read(SharedResources.productRepositoryProvider)
        .getCompanyProducts(operatingUser.companyId!);
  }
}

class NotificationsNotifier extends AsyncNotifier<List<AppNotification>> {
  @override
  Future<List<AppNotification>> build() async {
    final operatingUser = await ref.watch(
      SharedResources.userNotifierProvider.future,
    );
    if (operatingUser == null) return [];

    return await ref
        .read(SharedResources.notificationRepositoryProvider)
        .getMyNotifications();
  }

  Future<void> markNotificationAsRead(AppNotification notification) async {
    await ref
        .read(SharedResources.notificationRepositoryProvider)
        .markAsRead(notification.id);
    state = await AsyncValue.guard(
      () => ref
          .read(SharedResources.notificationRepositoryProvider)
          .getMyNotifications(),
    );
  }
}

class CompanySettingsNotifier extends AsyncNotifier<CompanySetting?> {
  @override
  Future<CompanySetting?> build() async {
    // 1. Watch the user to get the companyId
    final operatingUser = await ref.watch(
      SharedResources.userNotifierProvider.future,
    );

    if (operatingUser?.companyId == null) return null;

    // 2. Fetch the initial settings from the repository
    return await ref
        .read(SharedResources.settingsRepositoryProvider)
        .getCompanySettings(operatingUser!.companyId!);
  }

  /// Update settings and refresh the state
  Future<void> updateSettings(CompanySetting settings) async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      await ref
          .read(SharedResources.settingsRepositoryProvider)
          .updateSettings(settings);
      return settings;
    });
  }

  /// Helper to update just the inventory method
  Future<void> setInventoryMethod(String method) async {
    final currentSettings = state.value;
    if (currentSettings == null) return;

    final updated = currentSettings.copyWith(inventoryMethod: method);
    await updateSettings(updated);
  }
}

class InventoryNotifier extends AsyncNotifier<List<InventoryItem>> {
  @override
  Future<List<InventoryItem>> build() async {
    final operatingUser = await ref.watch(
      SharedResources.userNotifierProvider.future,
    );
    if (operatingUser == null) return [];

    // Watch the location to ensure we refresh if the manager switches branches
    final location = await ref
        .watch(SharedResources.locationRepositoryProvider)
        .getManagerLocation(operatingUser.id);

    final locationId = location.id;

    // 1. Fetch from repository
    final List<InventoryItem> items = await ref
        .read(SharedResources.inventoryRepositoryProvider)
        .getLocationInventory(locationId);

    // 2. FORCE the sort in Dart (Case-Insensitive A-Z)
    // This ensures that even if the DB query has a quirk, the UI gets A-Z.
    items.sort(
      (a, b) =>
          a.productName.toLowerCase().compareTo(b.productName.toLowerCase()),
    );

    return items;
  }
}

class ProductFootprintNotifier
    extends FamilyAsyncNotifier<List<ProductFootprint>, String> {
  @override
  Future<List<ProductFootprint>> build(String arg) async {
    // Note: Use 'arg' or rename to 'locationId' as it's passed from the provider
    final operatingUser = await ref.watch(
      SharedResources.userNotifierProvider.future,
    );

    // It's safer to check for null/empty state here
    if (operatingUser == null) return [];

    // Use watch or read depending on if the repository itself can change
    return ref
        .read(SharedResources.footprintRepositoryProvider)
        .getLocationHistory(arg);
  }
}

class LocationFootprintNotifier extends AsyncNotifier<List<ProductFootprint>> {
  @override
  Future<List<ProductFootprint>> build() async {
    final operatingUser = await ref.watch(
      SharedResources.userNotifierProvider.future,
    );
    if (operatingUser == null) return [];
    final location = await ref
        .watch(SharedResources.locationRepositoryProvider)
        .getManagerLocation(operatingUser.id);
    final locationId = location.id;
    return ref
        .read(SharedResources.footprintRepositoryProvider)
        .getLocationHistory(locationId);
  }
}

class CompanyFootprintNotifier extends AsyncNotifier<List<ProductFootprint>> {
  @override
  Future<List<ProductFootprint>> build() async {
    final operatingUser = await ref.watch(
      SharedResources.userNotifierProvider.future,
    );
    if (operatingUser == null) return [];
    return ref
        .read(SharedResources.footprintRepositoryProvider)
        .getCompanyHistory(operatingUser.companyId!);
  }
}

class ProductCategoryNotifier extends AsyncNotifier<List<ProductCategory>> {
  @override
  Future<List<ProductCategory>> build() async {
    final operatingUser = await ref.watch(
      SharedResources.userNotifierProvider.future,
    );
    if (operatingUser == null) return [];
    return ref
        .read(SharedResources.categoryRepositoryProvider)
        .getCompanyCategories(operatingUser.companyId!);
  }
}

class SalesNotifier extends AsyncNotifier<List<Sale>> {
  @override
  Future<List<Sale>> build() async {
    final operatingUser = await ref.watch(
      SharedResources.userNotifierProvider.future,
    );
    if (operatingUser == null) return [];
    return ref
        .read(SharedResources.salesRepositoryProvider)
        .getAllSales(operatingUser.companyId!);
  }
}

class SalesByLocationNotifier extends AsyncNotifier<List<Sale>> {
  @override
  Future<List<Sale>> build() async {
    final operatingUser = await ref.watch(
      SharedResources.userNotifierProvider.future,
    );
    if (operatingUser == null) return [];
    final location = await ref
        .watch(SharedResources.locationRepositoryProvider)
        .getManagerLocation(operatingUser.id);
    final locationId = location.id;
    return ref
        .read(SharedResources.salesRepositoryProvider)
        .getSalesByLocation(locationId);
  }
}

class CustomerNotifier extends AsyncNotifier<List<Customer>> {
  @override
  Future<List<Customer>> build() async {
    final operatingUser = await ref.watch(
      SharedResources.userNotifierProvider.future,
    );
    if (operatingUser == null) return [];
    return ref
        .read(SharedResources.customerRepositoryProvider)
        .getAllCustomers(operatingUser.companyId!);
  }
}

class PendingTransferNotifier extends AsyncNotifier<List<PendingTransfer>> {
  @override
  Future<List<PendingTransfer>> build() async {
    // 1. Watch the user to get the companyId and ensure authentication
    final operatingUser = await ref.watch(
      SharedResources.userNotifierProvider.future,
    );

    if (operatingUser == null || operatingUser.companyId == null) {
      return [];
    }

    final repository = ref.read(SharedResources.transferRepositoryProvider);

    // 2. Setup Real-time listener
    // We subscribe to the stream and update the state whenever the DB changes
    final controller = StreamController<List<PendingTransfer>>();

    final subscription = repository.watchPendingTransfers().listen((transfers) {
      state = AsyncData(transfers);
    });

    // 3. Clean up the subscription when the provider is disposed
    ref.onDispose(() {
      subscription.cancel();
      controller.close();
    });

    // 4. Return initial data
    return repository.getPendingTransfers(operatingUser.companyId!);
  }

  /// Approves a transfer via the RPC automation
  Future<void> approveTransfer(String transferId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref
          .read(SharedResources.transferRepositoryProvider)
          .respondToTransfer(transferId, true);
      // The real-time listener will automatically update the list,
      // but we return the current list filtered as a fallback.
      return state.value ?? [];
    });
  }

  /// Rejects a transfer via the RPC automation
  Future<void> rejectTransfer(String transferId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref
          .read(SharedResources.transferRepositoryProvider)
          .respondToTransfer(transferId, false);
      return state.value ?? [];
    });
  }
}

class ProfilesNotifier extends AsyncNotifier<List<UserProfile>> {
  @override
  Future<List<UserProfile>> build() async {
    final operatingUser = await ref.watch(
      SharedResources.userNotifierProvider.future,
    );
    if (operatingUser == null) return [];
    return await ref
        .read(SharedResources.profileRepositoryProvider)
        .getCompanyEmployees(companyId: operatingUser.companyId!);
  }
}

class StockTransfersNotifier extends AsyncNotifier<List<StockTransfer>> {
  @override
  Future<List<StockTransfer>> build() async {
    final operatingUser = await ref.watch(
      SharedResources.userNotifierProvider.future,
    );
    if (operatingUser == null) return [];
    return await ref
        .read(SharedResources.transferRepositoryProvider)
        .getAllStockTransfers(operatingUser.companyId!);
  }
}

class ReturnInwardsNotifier extends AsyncNotifier<List<ReturnInward>> {
  @override
  Future<List<ReturnInward>> build() async {
    final operatingUser = SharedResources.managerProfile;
    if (operatingUser == null) return [];
    final items = await ref
        .read(SharedResources.returnInwardRepositoryProvider)
        .getCompanyReturns(operatingUser.companyId!);

    debugPrint("ReturnInwardsNotifier: companyId=$items");
    return await ref
        .read(SharedResources.returnInwardRepositoryProvider)
        .getCompanyReturns(operatingUser.companyId!);
  }
}

class ReturnOutwardsNotifier extends AsyncNotifier<List<ReturnOutward>> {
  @override
  Future<List<ReturnOutward>> build() async {
    // 1. Watch the user to get the current company context
    // Using .future because userNotifier is likely an AsyncNotifier itself
    final operatingUser = await ref.watch(
      SharedResources.userNotifierProvider.future,
    );

    if (operatingUser == null || operatingUser.companyId == null) {
      return [];
    }

    // 2. Read the repository and fetch data
    final repository = ref.read(
      SharedResources.returnOutwardRepositoryProvider,
    );
    return await repository.getCompanyReturnsOutward(operatingUser.companyId!);
  }

  /// Refreshes the list manually (e.g., after a successful return creation)
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => build());
  }
}

class PurchaseOrdersNotifier extends AsyncNotifier<List<PurchaseOrder>> {
  @override
  Future<List<PurchaseOrder>> build() async {
    final operatingUser = await ref.watch(
      SharedResources.userNotifierProvider.future,
    );
    if (operatingUser == null) return [];
    return await ref
        .read(SharedResources.purchaseRepositoryProvider)
        .getCompanyPurchaseOrders(operatingUser.companyId!);
  }
}

class SuppliersNotifier extends AsyncNotifier<List<Supplier>> {
  @override
  Future<List<Supplier>> build() async {
    // 1. Watch the user to get the companyId and ensure authentication
    final operatingUser = await ref.watch(
      SharedResources.userNotifierProvider.future,
    );

    if (operatingUser == null || operatingUser.companyId == null) {
      return [];
    }

    final repository = ref.read(SharedResources.supplierRepositoryProvider);

    // 2. Setup Real-time listener
    // We subscribe to the stream and update the state whenever the DB changes
    final controller = StreamController<List<Supplier>>();

    final subscription = repository.watchSuppliers(operatingUser.companyId!).listen((suppliers) {
      state = AsyncData(suppliers);
    });

    // 3. Clean up the subscription when the provider is disposed
    ref.onDispose(() {
      subscription.cancel();
      controller.close();
    });

    // 4. Return initial data
    return repository.searchSuppliers(operatingUser.companyId!, '');
  }
}

class UserSettingsNotifier extends AsyncNotifier<UserSettings?> {
  @override
  Future<UserSettings?> build() async {
    final operatingUser = await ref.watch(
      SharedResources.userNotifierProvider.future,
    );
    if (operatingUser == null) return null;
    return await ref
        .read(SharedResources.profileSettingsRepositoryProvider)
        .getUserSettings(operatingUser.id);
  }
}
