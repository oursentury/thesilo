import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:thesilo/data_services/inventory/inventory_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/shared_resources.dart';

// Change return type to List<pw.Widget>
List<pw.Widget> buildStockTrackingBody(
  pw.Context context,
  List<InventoryItem> items,
  List<Product> products,
) {
  final formatter = NumberFormat.currency(locale: 'en_US', symbol: 'N');
  const textColor = PdfColor.fromInt(0xFF2D2A6E);

  return [
    // 1. Top Status Bar - Now a direct child of the MultiPage list
    pw.Container(
      width: double.infinity,
      alignment: pw.Alignment.center,
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Text(
        '${SharedResources.managerLocation?.name ?? "STORES"} STOCK PRINTOUT AS AT ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}',
        style: pw.TextStyle(
          color: textColor,
          fontSize: 9,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    ),
    pw.Divider(color: textColor, thickness: 1),
    pw.SizedBox(height: 10),

    // 2. Product Table - Because it's a direct child of MultiPage, it can now split rows across pages
    pw.TableHelper.fromTextArray(
      context: context,
      border: pw.TableBorder.all(color: textColor, width: 0.5),
      headerStyle: pw.TextStyle(
        color: textColor,
        fontSize: 8,
        fontWeight: pw.FontWeight.bold,
      ),
      cellStyle: pw.TextStyle(
        color: textColor,
        fontSize: 8,
      ),
      headers: ['Description', 'UOM', 'Qty On Hand', 'Unit Price'],
      data: items.map((item) {
        // 1. Find the product
        final product = products.firstWhere(
          (p) => p.id == item.productId,
          orElse: () {
            // DEBUG: This will tell you if the ID is missing in the products list
            print('Could not find product for ID: ${item.productId}');
            return Product.empty();
          },
        );

        // 2. Extract values with high-visibility fallbacks
        final String name = product.name.isEmpty ? 'MISSING NAME (${item.productId})' : product.name;
        final String uom = product.unitOfMeasurement.isEmpty ? 'UNIT' : product.unitOfMeasurement;
        final String qty = item.quantityOnHand.toString();

        // Ensure costPrice isn't null. If it is, 0.0 will show 'N 0.00'
        // instead of an empty cell.
        final String price = formatter.format(product.costPrice ?? 0.0);

        return [name, uom, qty, price];
      }).toList(),
      columnWidths: {
        0: const pw.FlexColumnWidth(3),
        1: const pw.FlexColumnWidth(1),
        2: const pw.FlexColumnWidth(1),
        3: const pw.FlexColumnWidth(1.5),
      },
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.center,
        2: pw.Alignment.center,
        3: pw.Alignment.centerRight,
      },
    ),

    // Footer Total
    pw.Table(
      border: pw.TableBorder.all(color: textColor, width: 1),
      children: [
        pw.TableRow(
          children: [
            pw.Container(
              alignment: pw.Alignment.center,
              padding: const pw.EdgeInsets.all(4),
              child: pw.Text(
                'Total Cost (${SharedResources.managerCompanySetting!.reportingCurrency})',
                style: pw.TextStyle(
                  fontSize: 8,
                  color: textColor,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.Container(
              alignment: pw.Alignment.centerRight,
              padding: const pw.EdgeInsets.all(4),
              child: pw.Text(
                formatter.format(calculateTotalInventoryValue(items, products)),
                style: pw.TextStyle(
                  fontSize: 8,
                  color: textColor,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  ];
}


double calculateTotalInventoryValue(List<InventoryItem> items, List<Product> products) {
  double total = 0.0;
  for (final item in items) {
    final product = products.firstWhere(
      (p) => p.id == item.productId,
      orElse: () => Product.empty(),
    );
    total += item.quantityOnHand * (product.costPrice ?? 0.0);
  }
  return total;
}
