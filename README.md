# The Silo

A Flutter desktop inventory and sales management application built with Riverpod state management and Supabase backend.

## Features

- **Multi-role Authentication**: Support for ADMIN, SUPER_ADMIN, and CLERK roles
- **Inventory Management**: Track stock at multiple locations with real-time updates
- **Sales & Invoicing**: Generate proforma and final invoices with PDF export
- **Purchase Orders**: Create and manage purchase orders from suppliers
- **Stock Transfers**: Transfer inventory between locations with approval workflow
- **Customer & Supplier Management**: Full CRM capabilities
- **Product Categories**: Organize products with hierarchical categories
- **Financial Tracking**: Monitor returns, adjustments, and footprint history

## Architecture

- **State Management**: Riverpod (AsyncNotifier pattern)
- **Backend**: Supabase (PostgreSQL + Realtime)
- **UI Framework**: Flutter with Forui component library
- **PDF Generation**: printing package with pdf widgets

## Key Optimizations

### Idempotent Async Operations
All "Add" and "Generate" buttons now track loading state to prevent duplicate submissions. A loading spinner is displayed during async operations.

### Cache Invalidation
- Automatic cache invalidation every 2 minutes via `CacheInvalidationService`
- Immediate cache refresh on data mutations (add/update operations)
- Proper Riverpod provider invalidation patterns

### Error Handling
All async operations wrapped with try-catch-finally blocks for proper resource cleanup and user feedback.

### Memory Management
Controllers are properly disposed in StatefulWidgets to prevent memory leaks.

## Setup

1. Configure environment variables:
   - `.env.dev` for development
   - `.env.prod` for production

2. Required Supabase tables and views:
   - `customers`, `products`, `locations`, `suppliers`
   - `sales`, `purchases`, `transfers`
   - `customer_stats` view for optimized queries
   - `app_config` for application settings

3. Run the application:
   ```bash
   flutter run
   ```

## Dependencies

- `flutter_riverpod` - State management
- `supabase_flutter` - Database and auth
- `forui` - UI components
- `printing` - PDF generation
- `go_router` - Navigation
- `window_manager` - Desktop window control

## Project Structure

```
lib/
├── app_screens/          # UI screens organized by feature
├── data_services/        # Repository layer for data access
├── custom_widgets/       # Reusable UI components
├── helper_functions/     # Utility functions
├── shared_notifiers.dart # Riverpod notifiers with cache service
├── shared_resources.dart # Provider definitions
└── theme/                # App theming
```