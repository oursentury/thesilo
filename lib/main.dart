import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thesilo/app_screens/authentication/auth_shell.dart';
import 'package:thesilo/app_screens/authentication/shell_contents/auth_validation.dart';
import 'package:thesilo/app_screens/authentication/shell_contents/company_profiling.dart';
import 'package:thesilo/app_screens/authentication/shell_contents/decision_tree.dart';
import 'package:thesilo/app_screens/authentication/shell_contents/passwordles_auth.dart';
import 'package:thesilo/app_screens/authentication/shell_contents/user_profiling.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/app_screens/service_unavailable.dart';
import 'package:thesilo/app_screens/silos_dashboard/dash_shell.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/admin_nav.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/adjustments/adjust-stock.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/adjustments/adjustments.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/categories/categories.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/categories/create.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/locations/create.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/locations/locations.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/monitoring/comp_activities/company_sales.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/monitoring/comp_activities/company_transfers.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/monitoring/dashboard/dashboard.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/operators/operators.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/products/create.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/products/products.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/purchases/line_items.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/purchases/purchase_order/finalize_order.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/purchases/purchase_order/generate_order.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/purchases/purchase_order/item_purchases.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/return_outward/returned_items.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/return_outward/returns_outward.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/settings/company_settings.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/stock_available/stock_available.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/suppliers/create.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/suppliers/suppliers.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/default_nav.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/customers/customers.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/pending_transfers/transfer_notes/generate_note.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/pending_transfers/transfer_notes/pending_transfers.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/pending_transfers/transfer_notes/view_transferred_items.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/product_sales/line_items.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/product_sales/sales_invoices/generate_invoice.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/product_sales/sales_invoices/product_sales.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/return_inward/returned_items.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/return_inward/returns_inward.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/stock_at_location/stock_tracking.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/stock_at_location/track_new_stock.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/stock_transfers/stock_transfers.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/footprint.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/profile.dart';
import 'package:thesilo/app_screens/silos_dashboard/unauthorized.dart';
import 'package:thesilo/data_services/product_sales/sold_items/sold_item_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/data_services/purchases/purchase_model.dart';
import 'package:thesilo/data_services/purchases/purchased_items.dart';
import 'package:thesilo/data_services/return_inward/returned_item_model.dart';
import 'package:thesilo/data_services/return_outward/returned_item_model.dart';
import 'package:thesilo/data_services/transfers/transferred_item.dart';
import 'package:thesilo/helper_functions/miscellaneous.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/shared_notifiers.dart';
import 'package:thesilo/theme/theme.dart';
import 'package:thesilo/theme/theme_extensions.dart';
import 'package:window_manager/window_manager.dart';

// ────────────────────────────────────────────────────────────────
// Router Configuration
// ────────────────────────────────────────────────────────────────

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final goRouter = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    redirect: (BuildContext context, GoRouterState state) {
      final container = ProviderScope.containerOf(context);

      // 1. Internet check (highest priority)
      final internetStatus = container.read(
        SharedResources.internetStatusProvider,
      );
      final bool isAtErrorPage = state.uri.path == '/503-service-unavailable';

      if (internetStatus.value == InternetStatus.disconnected) {
        if (!isAtErrorPage) {
          return '/503-service-unavailable';
        }
        return null; // Stop redirecting if we're already there
      }

      // 2. Auth & role based redirection
      final session = Supabase.instance.client.auth.currentSession;
      final isLoggedIn = session != null;
      final role =
          session?.user.appMetadata['role']?.toString().toUpperCase() ?? '';
      final fullName = session?.user.appMetadata['full_name']?.toString() ?? '';
      final companyId =
          session?.user.appMetadata['company_id']?.toString() ?? '';

      final path = state.uri.path;
      final goingToAuth = path.startsWith('/auth/');
      final goingToAdmin = path.startsWith('/admin/');
      final goingToClerk = path.startsWith('/clerk/');

      if (!isLoggedIn && !goingToAuth) {
        return '/auth/passwordless';
      }

      if (isLoggedIn) {
        if ((role == 'ADMIN' || role == 'SUPER_ADMIN')) {
          // If they are already going to an admin page, let them through!
          if (path.startsWith('/admin')) return null;

          // If they are logged in as admin but NOT on an admin page, send them there
          return '/admin/locations';
        }
        if (role == 'CLERK') {
          if (path.startsWith('/clerk')) return null;
          return '/clerk/stock-tracking';
        }
        // Fallback if role doesn't match any dashboard
        if (fullName.isEmpty &&
            (!goingToClerk && !goingToAdmin && !goingToAuth)) {
          return '/auth/user-profiling';
        }
        if (companyId.isEmpty && !goingToAuth) {
          return '/auth/decision/${Supabase.instance.client.auth.currentSession?.user.id}';
        } else {
          return !goingToAuth ? '/unauthorized' : state.uri.path;
        }
      }

      return null;
    },
    routes: <RouteBase>[
      // ── Utility / error pages ───────────────────────────────────────
      GoRoute(
        path: '/503-service-unavailable',
        pageBuilder: (context, state) => slideTransitionPage(
          state: state,
          child: const AuthShell(child: ServiceUnavailable()),
        ),
      ),
      GoRoute(
        path: '/unauthorized',
        pageBuilder: (context, state) => slideTransitionPage(
          state: state,
          child: const AuthShell(child: UnauthorizedScreen()),
        ),
      ),

      // ── Auth flow ───────────────────────────────────────────────────
      ShellRoute(
        builder: (context, state, child) => AuthShell(child: child),
        routes: [
          GoRoute(
            path: '/auth/passwordless',
            pageBuilder: (context, state) => slideTransitionPage(
              state: state,
              child: const PasswordlessAuth(),
            ),
          ),
          GoRoute(
            path: '/auth/validation/:email',
            pageBuilder: (context, state) => slideTransitionPage(
              state: state,
              child: AuthValidation(
                userEmail: state.pathParameters['email'] ?? '',
              ),
            ),
          ),
          GoRoute(
            path: '/auth/user-profiling',
            pageBuilder: (context, state) =>
                slideTransitionPage(state: state, child: const UserProfiling()),
          ),
          GoRoute(
            path: '/auth/decision/:userId',
            pageBuilder: (context, state) => slideTransitionPage(
              state: state,
              child: DecisionTree(
                userProfileId: state.pathParameters['userId'] ?? '',
              ),
            ),
          ),
          GoRoute(
            path: '/auth/company/:userId',
            pageBuilder: (context, state) => slideTransitionPage(
              state: state,
              child: CompanyProfiling(
                userProfileId: state.pathParameters['userId'] ?? '',
              ),
            ),
          ),
        ],
      ),

      // ── Admin Dashboard ─────────────────────────────────────────────
      ShellRoute(
        builder: (context, state, child) {
          final isSuperAdministrator = ref.watch(
            SharedResources.superAdminRoleProvider,
          );
          final selectedIndex = _getAdminNavIndex(
            state.uri.path,
            isSuperAdministrator,
          );
          return DashShell(
            version: SharedResources.packageInfo!.version,
            child: AdminNavShell(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) =>
                  _navigateAdmin(context, index, isSuperAdministrator),
              child: child,
            ),
          );
        },
        routes: [
          GoRoute(
            path: '/admin/locations',
            pageBuilder: (context, state) =>
                slideTransitionPage(state: state, child: const Locations()),
            routes: [
              GoRoute(
                path: 'create',
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: const CreateLocation(),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/admin/operators',
            pageBuilder: (context, state) =>
                slideTransitionPage(state: state, child: const Operators()),
          ),
          GoRoute(
            path: '/admin/settings',
            pageBuilder: (context, state) => slideTransitionPage(
              state: state,
              child: const CompanySettings(),
            ),
          ),
          GoRoute(
            path: '/admin/purchase-orders',
            pageBuilder: (context, state) => slideTransitionPage(
              state: state,
              child: const PurchaseOrders(),
            ),
            routes: [
              GoRoute(
                path: 'generate-order',
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: const GenerateOrder(),
                ),
              ),
              GoRoute(
                path: 'finalize-order',
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: FinalizeOrder(purchase: state.extra as PurchaseOrder),
                ),
              ),
              GoRoute(
                path: 'line-items/:orderNumber',
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: ViewPurchasedLineItems(
                    orderNumber: state.pathParameters['orderNumber']!,
                    purchasedItems: state.extra as List<PurchaseOrderItem>,
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/admin/suppliers',
            pageBuilder: (context, state) =>
                slideTransitionPage(state: state, child: const Suppliers()),
            routes: [
              GoRoute(
                path: 'add-supplier',
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: const CreateSupplier(),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/admin/products',
            pageBuilder: (context, state) =>
                slideTransitionPage(state: state, child: const Products()),
            routes: [
              GoRoute(
                path: 'create',
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: const CreateProduct(),
                ),
              ),
            ],
          ),

          GoRoute(
            path: '/admin/transfers',
            pageBuilder: (context, state) => slideTransitionPage(
              state: state,
              child: const CompanyStockTransfers(),
            ),
            routes: [
              GoRoute(
                path: 'transferred-items/:transferNumber',
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: ViewTransferredItems(
                    ancestor: 'Stock Transfers',
                    transferNumber: state.pathParameters['transferNumber']!,
                    transferredItems: state.extra as List<TransferredItem>,
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/admin/customers',
            pageBuilder: (context, state) => slideTransitionPage(
              state: state,
              child: Customers(customerName: state.extra as String?),
            ),
          ),
          GoRoute(
            path: '/admin/categories',
            pageBuilder: (context, state) =>
                slideTransitionPage(state: state, child: const Categories()),
            routes: [
              GoRoute(
                path: 'create',
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: const CreateCategory(),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/admin/returns-outward',
            pageBuilder: (context, state) => slideTransitionPage(
              state: state,
              child: const ReturnsOutward(),
            ),
            routes: [
              GoRoute(
                path:
                    'returned-items/:returnNumber', // Removed leading slash for nested route
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: ViewOutwardReturnedItems(
                    returnNumber: state.pathParameters['returnNumber']!,
                    returnedItems: state.extra as List<OutwardReturnedItem>,
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/admin/stock-available',
            pageBuilder: (context, state) => slideTransitionPage(
              state: state,
              child: const StockAvailable(),
            ),
            routes: [
              GoRoute(
                path: 'footprint/:locationId',
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: ItemFootprint(
                    product: state.extra as Product,
                    locationId: state.pathParameters['locationId']!,
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/admin/adjustments',
            pageBuilder: (context, state) =>
                slideTransitionPage(state: state, child: const Adjustments()),
            routes: [
              GoRoute(
                path: 'adjust-stock',
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: const AdjustStock(),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/admin/sales',
            pageBuilder: (context, state) => slideTransitionPage(
              state: state,
              child: const CompanyProductSales(),
            ),
            routes: [
              GoRoute(
                path: 'sold-items/:invoice',
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: ViewLineItems(
                    invoiceNumber: state.pathParameters['invoice']!,
                    soldItems: state.extra as List<SoldItem>,
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/admin/dashboard',
            pageBuilder: (context, state) =>
                slideTransitionPage(state: state, child: const Dashboard()),
          ),
          GoRoute(
            path: '/admin/profile',
            pageBuilder: (context, state) => slideTransitionPage(
              state: state,
              child: const ProfileManagement(),
            ),
          ),
        ],
      ),

      // ── Clerk (Default) Dashboard ───────────────────────────────────
      ShellRoute(
        builder: (context, state, child) {
          final selectedIndex = _getClerkNavIndex(state.uri.path);
          return DashShell(
            version: SharedResources.packageInfo!.version,
            child: DefaultNavShell(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) => _navigateClerk(context, index),
              child: child,
            ),
          );
        },
        routes: [
          GoRoute(
            path: '/clerk/product-sales',
            pageBuilder: (context, state) =>
                slideTransitionPage(state: state, child: const ProductSales()),
            routes: [
              GoRoute(
                path: 'generate-invoice',
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: const GenerateInvoice(),
                ),
              ),
              GoRoute(
                path: 'sold-items/:invoice',
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: ViewLineItems(
                    invoiceNumber: state.pathParameters['invoice']!,
                    soldItems: state.extra as List<SoldItem>,
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/clerk/customers',
            pageBuilder: (context, state) => slideTransitionPage(
              state: state,
              child: Customers(customerName: state.extra as String?),
            ),
          ),
          GoRoute(
            path: '/clerk/stock-transfers',
            pageBuilder: (context, state) => slideTransitionPage(
              state: state,
              child: const StockTransfers(),
            ),
            routes: [
              GoRoute(
                path: 'transferred-items/:transferNumber',
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: ViewTransferredItems(
                    ancestor: 'Stock Transfers',
                    transferNumber: state.pathParameters['transferNumber']!,
                    transferredItems: state.extra as List<TransferredItem>,
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/clerk/returns-inward',
            pageBuilder: (context, state) =>
                slideTransitionPage(state: state, child: const ReturnsInward()),
            routes: [
              GoRoute(
                path:
                    'returned-items/:returnNumber', // Removed leading slash for nested route
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: ViewReturnedItems(
                    returnNumber: state.pathParameters['returnNumber']!,
                    returnedItems: state.extra as List<ReturnedItem>,
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/clerk/pending-transfers',
            pageBuilder: (context, state) => slideTransitionPage(
              state: state,
              child: const PendingTransfers(),
            ),
            routes: [
              GoRoute(
                path: 'generate-note',
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: const GenerateTransferNote(),
                ),
              ),
              GoRoute(
                path: 'transferred-items/:transferNumber/:transferId/:location',
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: ViewTransferredItems(
                    ancestor: 'Pending Transfers',
                    transferNumber: state.pathParameters['transferNumber']!,
                    transferId: state.pathParameters['transferId']!,
                    location: state.pathParameters['location']!,
                    transferredItems: state.extra as List<TransferredItem>,
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/clerk/stock-tracking',
            pageBuilder: (context, state) =>
                slideTransitionPage(state: state, child: const StockTracking()),
            routes: [
              GoRoute(
                path: 'track-new-stock',
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: const TrackNewStock(),
                ),
              ),
              GoRoute(
                path: 'footprint/:locationId',
                pageBuilder: (context, state) => slideTransitionPage(
                  state: state,
                  child: ItemFootprint(
                    product: state.extra as Product,
                    locationId: state.pathParameters['locationId']!,
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/clerk/profile',
            pageBuilder: (context, state) => slideTransitionPage(
              state: state,
              child: const ProfileManagement(),
            ),
          ),

          // Root → redirect
          GoRoute(
            path: '/',

            redirect: (context, state) {
              final session = Supabase.instance.client.auth.currentSession;

              if (session == null) return '/auth/passwordless';

              final role =
                  session.user.appMetadata['role']?.toString().toUpperCase() ??
                  '';

              if (role == 'ADMIN' || role == 'SUPER_ADMIN') {
                return '/admin/dashboard';
              }

              if (role == 'CLERK') return '/clerk/stock-tracking';

              return '/auth/passwordless';
            },
          ),
        ],
      ),
    ],
  );
});

Page<dynamic> slideTransitionPage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(
      milliseconds: 250,
    ), // Slightly longer for the bounce
    reverseTransitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      // 1. Enter Transition (Slide in from right)
      final enterTween = Tween<Offset>(
        begin: const Offset(-1, 0),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOut)); // Added personality/bounce

      // 2. Exit Transition (Slide out to the left)
      final exitTween = Tween<Offset>(
        begin: Offset.zero,
        end: const Offset(0.3, 0), // Slides slightly left to give depth
      ).chain(CurveTween(curve: Curves.easeIn));

      return SlideTransition(
        position: animation.drive(enterTween),
        child: SlideTransition(
          position: secondaryAnimation.drive(exitTween),
          child: child,
        ),
      );
    },
  );
}

// ── Navigation helpers ──────────────────────────────────────────────
int _getAdminNavIndex(String path, bool isSuperAdministrator) {
  if (path.contains('/admin/locations')) return isSuperAdministrator ? 0 : 0;
  if (path.contains('/admin/locations/create')) {
    return isSuperAdministrator ? 0 : 0;
  }
  if (path.contains('/admin/operators')) return isSuperAdministrator ? 1 : 1;
  if (path.contains('/admin/settings')) return isSuperAdministrator ? 2 : 10;
  if (path.contains('/admin/suppliers')) return isSuperAdministrator ? 3 : 2;
  if (path.contains('/admin/purchase-orders')) {
    return isSuperAdministrator ? 4 : 3;
  }
  if (path.contains('/admin/purchase-orders/generate-order')) {
    return isSuperAdministrator ? 4 : 3;
  }
  if (path.contains('/admin/purchase-orders/finalize-order')) {
    return isSuperAdministrator ? 4 : 3;
  }
  if (path.contains('/admin/categories')) return isSuperAdministrator ? 5 : 4;
  if (path.contains('/admin/products')) return isSuperAdministrator ? 6 : 5;
  if (path.startsWith('/admin/returns-outward')) {
    return isSuperAdministrator ? 7 : 6;
  }
  if (path.startsWith('/admin/returns-outward/outward-returned-items')) {
    return isSuperAdministrator ? 7 : 6;
  }
  if (path.contains('/admin/stock-available')) {
    return isSuperAdministrator ? 8 : 7;
  }
  if (path.contains('/admin/stock-available/footprint')) {
    return isSuperAdministrator ? 8 : 7;
  }
  if (path.contains('/admin/adjustments')) return isSuperAdministrator ? 9 : 8;
  if (path.contains('/admin/adjustments/adjust-stock')) {
    return isSuperAdministrator ? 9 : 8;
  }
  if (path.contains('/admin/sales')) return isSuperAdministrator ? 10 : 9;
  if (path.contains('/admin/customers')) return isSuperAdministrator ? 11 : 10;
  if (path.contains('/admin/transfers')) return isSuperAdministrator ? 12 : 11;
  if (path.contains('/admin/dashboard')) return isSuperAdministrator ? 13 : 12;
  if (path.contains('/admin/profile')) return isSuperAdministrator ? 14 : 13;
  return isSuperAdministrator ? 13 : 12;
}

int _getClerkNavIndex(String path) {
  final isBranch = SharedResources.managerLocation!.locationType == 'Branch';
  // Order from longest/most specific → shortest
  if (path.startsWith('/clerk/stock-tracking/track-new-stock')) {
    return isBranch ? 5 : 2;
  }
  if (path.startsWith('/clerk/stock-tracking')) return isBranch ? 5 : 2;
  if (path.startsWith('/clerk/stock-tracking/footprint')) {
    return isBranch ? 5 : 2;
  }
  if (path.startsWith('/clerk/product-sales/generate-invoice')) {
    return isBranch ? 0 : 2;
  }
  if (path.startsWith('/clerk/product-sales/sold-items')) {
    return isBranch ? 0 : 2;
  }
  if (path.startsWith('/clerk/product-sales')) return isBranch ? 0 : 2;
  if (path.startsWith('/clerk/customers')) return isBranch ? 1 : 2;
  if (path.startsWith('/clerk/returns-inward')) return isBranch ? 2 : 2;
  if (path.startsWith('/clerk/returns-inward/returned-items')) {
    return isBranch ? 2 : 2;
  }
  if (path.startsWith('/clerk/stock-transfers')) return isBranch ? 3 : 0;
  if (path.startsWith('/clerk/stock-transfers/transferred-items')) {
    return isBranch ? 3 : 0;
  }
  if (path.startsWith('/clerk/pending-transfers/generate-note')) {
    return isBranch ? 4 : 1;
  }
  if (path.startsWith('/clerk/pending-transfers')) return isBranch ? 4 : 1;
  if (path.startsWith('/clerk/pending-transfers/transferred-items')) {
    return isBranch ? 4 : 1;
  }
  if (path.startsWith('/clerk/profile')) return isBranch ? 6 : 3;
  return isBranch ? 0 : 2; // fallback
}

void _navigateAdmin(
  BuildContext context,
  int index,
  bool isSuperAdministrator,
) {
  final adminPaths = isSuperAdministrator
      ? [
          '/admin/locations',
          '/admin/operators',
          '/admin/settings',
          '/admin/suppliers',
          '/admin/purchase-orders',
          '/admin/categories',
          '/admin/products',
          '/admin/returns-outward',
          '/admin/stock-available',
          '/admin/adjustments',
          '/admin/sales',
          '/admin/customers',
          '/admin/transfers',
          '/admin/dashboard',
          '/admin/profile',
        ]
      : [
          '/admin/locations',
          '/admin/operators',
          '/admin/suppliers',
          '/admin/purchase-orders',
          '/admin/categories',
          '/admin/products',
          '/admin/returns-outward',
          '/admin/stock-available',
          '/admin/adjustments',
          '/admin/sales',
          '/admin/customers',
          '/admin/transfers',
          '/admin/dashboard',
          '/admin/profile',
        ];
  if (index >= 0 && index < adminPaths.length) {
    context.go(adminPaths[index]);
  }
}

void _navigateClerk(BuildContext context, int index) {
  final isBranch = SharedResources.managerLocation!.locationType == 'Branch';
  final clerkPaths = isBranch
      ? [
          '/clerk/product-sales', // 0 - Product Sales
          '/clerk/customers', // 1 - Customers
          '/clerk/returns-inward', // 2 - Return Inwards
          '/clerk/stock-transfers', // 3 - Stock Transfers
          '/clerk/pending-transfers', // 4 - Pending Transfers
          '/clerk/stock-tracking', // 5 - Stock Tracking
          '/clerk/profile', // 6 - Profile
        ]
      : [
          '/clerk/stock-transfers', // 0 - Stock Transfers
          '/clerk/pending-transfers', // 1 - Pending Transfers
          '/clerk/stock-tracking', // 2 - Stock Tracking
          '/clerk/profile', // 3 - Profile
        ];

  if (index >= 0 && index < clerkPaths.length) {
    context.go(clerkPaths[index]);
  }
}

// ────────────────────────────────────────────────────────────────
// Main App
// ────────────────────────────────────────────────────────────────

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();
  final isProduction = productionState;
  late final String? url;
  late final String? anonKey;

  if (isProduction) {
    await dotenv.load(fileName: ".env.prod");
    url = dotenv.env['SUPABASE_URL'];
    anonKey = dotenv.env['SUPABASE_ANON_KEY'];
  } else {
    await dotenv.load(fileName: ".env.dev");
    url = dotenv.env['SUPABASE_URL'];
    anonKey = dotenv.env['SUPABASE_ANON_KEY'];
  }

  if (url == null || anonKey == null) {
    throw Exception("Missing Supabase credentials in .env file");
  }

  await Supabase.initialize(url: url, anonKey: anonKey);
  SharedResources.packageInfo = await PackageInfo.fromPlatform();

  const windowOptions = WindowOptions(
    size: Size(1400, 800),
    minimumSize: Size(1400, 800),
    center: true,
    backgroundColor: Colors.transparent,
    titleBarStyle: TitleBarStyle.hidden,
    skipTaskbar: false,
  );

  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(ProviderScope(child: TheSiloApp()));
}

class TheSiloApp extends ConsumerStatefulWidget {
  const TheSiloApp({super.key});

  @override
  ConsumerState<TheSiloApp> createState() => _TheSiloAppState();
}

class _TheSiloAppState extends ConsumerState<TheSiloApp> {
  RealtimeChannel? _notificationChannel;
  bool _isInitializing = false;

  @override
  void initState() {
    super.initState();
    _notificationChannel = Miscellaneous.listenToNotifications(context, ref);
    _setupClerkResources();
    _setupAdminResources();
    CacheInvalidationService.startAutoInvalidation(ref);
  }

  @override
  void dispose() {
    CacheInvalidationService.stopAutoInvalidation();
    if (_notificationChannel != null) {
      ref
          .read(SharedResources.supabaseClientProvider)
          .removeChannel(_notificationChannel!);
    }
    super.dispose();
  }

  Future<void> _setupClerkResources() async {
    final session = Supabase.instance.client.auth.currentSession;
    final role = session?.user.appMetadata['role']?.toString().toUpperCase();

    if (role != 'CLERK' || SharedResources.managerLocation != null) return;

    setState(() => _isInitializing = true);
    try {
      final profile = await ref
          .read(SharedResources.profileRepositoryProvider)
          .getCurrentProfile();
      SharedResources.managerProfile = profile;

      if (profile != null) {
        SharedResources.managerLocation = await ref
            .read(SharedResources.locationRepositoryProvider)
            .getManagerLocation(profile.id);
        SharedResources.managerCompany = await ref
            .read(SharedResources.companyRepositoyProvider)
            .getMyCompany(profile.companyId!);
        SharedResources.managerCompanySetting = await ref
            .read(SharedResources.settingsRepositoryProvider)
            .getCompanySettings(profile.companyId!);
        SharedResources.managerSettings = await ref
            .read(SharedResources.profileSettingsRepositoryProvider)
            .getUserSettings(profile.id);
      }
      SharedResources.appConfig = await ref
          .read(SharedResources.supabaseClientProvider)
          .from('app_config')
          .select()
          .single();
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isInitializing = false);
    }
  }

  Future<void> _setupAdminResources() async {
    final session = Supabase.instance.client.auth.currentSession;
    final role = session?.user.appMetadata['role']?.toString().toUpperCase();

    if (role != 'ADMIN' && role != 'SUPER_ADMIN') return;

    setState(() => _isInitializing = true);
    try {
      final profile = await ref
          .read(SharedResources.profileRepositoryProvider)
          .getCurrentProfile();
      SharedResources.managerProfile = profile;

      if (profile != null) {
        SharedResources.managerCompany = await ref
            .read(SharedResources.companyRepositoyProvider)
            .getMyCompany(profile.companyId!);
        SharedResources.managerCompanySetting = await ref
            .read(SharedResources.settingsRepositoryProvider)
            .getCompanySettings(profile.companyId!);
        SharedResources.managerSettings = await ref
            .read(SharedResources.profileSettingsRepositoryProvider)
            .getUserSettings(profile.id);
      }
      SharedResources.appConfig = await ref
          .read(SharedResources.supabaseClientProvider)
          .from('app_config')
          .select()
          .single();
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isInitializing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = violetLight.copyWith(
      extensions: [
        Shell(color: const Color(0xFFF4F4F4)),
        TitleBar(height: 42),
        SiloTables(alternatingColor: const Color(0xFFF1F5F9)),
        Accent(color: const Color(0xFFFF00DD)),
      ],
    );
    final router = ref.watch(goRouter);

    ref.listen(SharedResources.internetStatusProvider, (prev, next) {
      if (next.value == InternetStatus.disconnected) {
        context.push('/503-service-unavailable');
      }
    });

    final isMainThreadBusy = ref.watch(SharedResources.threadActivityProvider);

    if (_isInitializing) {
      return const LockedThread();
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(color: context.theme.colors.background),
        MaterialApp.router(
          routerConfig: router,
          supportedLocales: FLocalizations.supportedLocales,
          localizationsDelegates: const [
            ...FLocalizations.localizationsDelegates,
          ],
          theme: theme.toApproximateMaterialTheme(),
          builder: (context, child) => FTheme(
            data: theme,
            child: FToaster(child: child!),
          ),
        ),
        if (isMainThreadBusy) const Positioned.fill(child: LockedThread()),
      ],
    );
  }
}
