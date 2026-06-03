import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/footprintout.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/data_services/product_footprint/product_footprint_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/data_services/user_profiles/profile_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/theme/theme_extensions.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ItemFootprint extends ConsumerStatefulWidget {
  final Product product;
  final String locationId;
  const ItemFootprint({super.key, required this.product, required this.locationId});

  @override
  ConsumerState<ItemFootprint> createState() => _ItemFootprintState();
}

class _ItemFootprintState extends ConsumerState<ItemFootprint> {
  @override
  void initState() {
    super.initState();
  }

  @override
  @override
  Widget build(BuildContext context) {
    final footprintAsync = ref.watch(SharedResources.productFootprintNotifierProvider(widget.locationId));
    final locationsAsync = ref.watch(SharedResources.locationsNotifierProvider);
    final operatorsAsync = ref.watch(SharedResources.employeesNotifierProvider);

    return footprintAsync.when(
      loading: () => const LockedThread(),
      error: (error, stackTrace) => Center(child: Text(error.toString())),
      data: (footprints) {
        footprints = footprints.where((p) => p.productId == widget.product.id).toList();
        return locationsAsync.when(
          loading: () => const LockedThread(),
          error: (error, stackTrace) => Center(child: Text(error.toString())),
          data: (locations) {
            return operatorsAsync.when(
              loading: () => const LockedThread(),
              error: (error, stackTrace) => Center(child: Text(error.toString())),
              data: (operators) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                  color: context.theme.colors.background,
                  alignment: Alignment.center,
                  child: Column(
                    spacing: 30,
                    children: [
                      // --- YOUR ORIGINAL BREADCRUMBS ---
                      Row(
                        children: [
                          const SizedBox(width: 10),
                          FBreadcrumb(
                            children: [
                              FBreadcrumbItem(onPress: null, child: const Text('The Silo')),
                              FBreadcrumbItem(current: false, onPress: null, child: const Text('Stock Available')),
                              FBreadcrumbItem(current: false, onPress: null, child: Text(locations.where((l) => l.id == widget.locationId).first.name)),
                              FBreadcrumbItem(current: false, onPress: null, child: const Text('FootPrint')),
                              FBreadcrumbItem(current: true, onPress: null, child: Text(widget.product.skuBase, style: context.theme.typography.sm.copyWith(
                                color: context.theme.extension<Accent>().color,
                              ),)),
                            ],
                          ),
                          const Expanded(child: SizedBox()),
                          FButton.icon(
                            onPress: () {
                              setState(() {
                                ref.invalidate(
                                  SharedResources.productFootprintNotifierProvider,
                                );
                              });
                            },
                            child: Icon(
                              FIcons.refreshCw,
                              color: context.theme.colors.primary,
                            ),
                          ),
                          const SizedBox(width: 10),

                          FButton.icon(
                            onPress: () async {
                              // Directly get the data from the providers' current state
                              final footprint = footprints;
                              final location = locationsAsync.valueOrNull;
                              final operators = operatorsAsync.valueOrNull;

                              if (location == null ||
                                  operators == null ||
                                  footprint.isEmpty) {
                                showFToast(
                                  context: context,
                                  title: const Text('No items to print'),
                                  description: const Text(
                                    'Please wait for the inventory to finish loading.',
                                  ),
                                );
                                return;
                              }
                              try {
                                ref.read(SharedResources.threadActivityProvider.notifier).state = true;
                                await Printing.layoutPdf(
                                  onLayout: (PdfPageFormat format) async {
                                  final pdf = pw.Document();

                                  pdf.addPage(
                                    pw.MultiPage(
                                      // Use standard A4 or the provided format with explicit margins
                                      pageFormat: format.copyWith(
                                        marginBottom: 20,
                                        marginTop: 20,
                                        marginLeft: 20,
                                        marginRight: 20,
                                      ),
                                      build: (pw.Context context) {
                                        // Spread the list here
                                        return buildFootprintBody(
                                          context,
                                          widget.product,
                                          location.firstWhere((loc) => loc.id == widget.locationId, orElse: () => Location.empty()),
                                          footprint,
                                          operators
                                        );
                                      },
                                    ),
                                  );

                                  return pdf.save();
                                },
                              );
                              } catch (e) {
                                if(context.mounted) {
                                  showFToast(
                                    context: context,
                                    title: const Text('Error during print operation'),
                                    description: Text(
                                      'Error: $e',
                                    ),
                                  );
                                }
                              } finally {
                                ref.read(SharedResources.threadActivityProvider.notifier).state = false;
                              }
                            },
                            child: Icon(
                              FIcons.printer,
                              color: context.theme.colors.primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          FButton.icon(
                            onPress: () => context.pop(),
                            child: Icon(FIcons.arrowLeft, color: context.theme.colors.primary),
                          ),
                        ],
                      ),

                      // --- TABLE LOGIC WITH THE FIX ---
                      Expanded(
                        child: footprints.isEmpty
                          ? const Center(child: Text("No footprint history found for this item."))
                          : InteractiveDataTable<ProductFootprint>(
                              items: footprints,
                              columns: [
                                InteractiveTableColumn(
                                  title: 'Sku Base',
                                  builder: (p) => _tableCell(context, widget.product.skuBase),
                                  flex: 2,
                                ),
                                InteractiveTableColumn(
                                  title: 'Operator',
                                  builder: (p) {
                                    final op = operators.firstWhere((e) => e.id == p.actorId, orElse: () => UserProfile.empty());
                                    return _tableCell(context, op.fullName ?? 'Unknown');
                                  },
                                  flex: 2,
                                ),
                                InteractiveTableColumn(
                                  title: 'Type',
                                  builder: (p) => _tableCell(context, p.operationType),
                                  flex: 2
                                ),
                                InteractiveTableColumn(
                                  title: 'Qty Before',
                                  builder: (p) => _tableCell(context, p.quantityBefore.toString()),
                                ),
                                InteractiveTableColumn(
                                  title: 'Qty Change',
                                  builder: (p) => _tableCell(context, p.quantityChange.toString()),
                                ),
                                InteractiveTableColumn(
                                  title: 'Qty After',
                                  builder: (p) => _tableCell(context, p.quantityAfter.toString()),
                                ),
                                InteractiveTableColumn(
                                  title: 'Created At',
                                  builder: (p) => _tableCell(context, DateFormat('yyyy-MM-dd HH:mm').format(p.createdAt)),
                                  flex: 2
                                ),
                              ],
                            ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
  // Small helper to keep your cell styling consistent without repeating code
  Widget _tableCell(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        text,
        style: context.theme.typography.sm.copyWith(
          color: context.theme.colors.primary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
