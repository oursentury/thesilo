import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/purchases/printout/draft_notifier.dart';
import 'package:thesilo/data_services/companies/company_model.dart';
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/data_services/product_sales/sold_items/sold_item_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/data_services/suppliers/supplier_model.dart';

pw.Widget buildOrderBody(
  pw.Context context,
  Company company,
  List<Location> locations,
  List<Supplier> suppliers,
  String copyTitle,
  List<Product> products,
  OrderDraft draft,
) {
  const primaryColor = PdfColor.fromInt(
    0xFFD919FF,
  ); // That pink/magenta from your design
  const textColor = PdfColor.fromInt(0xFF2D2A6E); // The dark blue/purple text
  final location = draft.purchase.targetLocationId == '' ? Location.empty() : locations.firstWhere((l) => l.id == draft.purchase.targetLocationId, orElse: () => Location.empty());
  final supplier = draft.purchase.supplierId == '' ? Supplier.empty() : suppliers.firstWhere((s) => s.id == draft.purchase.supplierId, orElse: () => Supplier.empty());
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      // Top Status Bar
      pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.symmetric(vertical: 4),
        child: pw.Text(
          'PURCHASE ORDER: $copyTitle :: ${draft.purchase.orderNumber} :: ${draft.purchase.orderedAt} :: ${draft.purchase.status.value}',
          style: pw.TextStyle(
            color: textColor,
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ),
      pw.Divider(color: textColor),
      pw.SizedBox(height: 10),
      pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          company.name,
          style: pw.TextStyle(
            color: primaryColor,
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ),
      pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          'Company Email: ${company.businessEmail}',
          style: pw.TextStyle(
            fontSize: 10,
            color: textColor,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ),
      pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          'Head Quarters: No. ${company.address['building_number']}, ${company.address['address_line']}, Zip: ${company.address['zip_code']}',
          style: pw.TextStyle(
            fontSize: 10,
            color: textColor,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ),
      pw.SizedBox(height: 10),
      pw.Text(
        'From Supplier: ${supplier.name}, ${supplier.address}',
        style: pw.TextStyle(
          fontSize: 10,
          color: textColor,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
      pw.SizedBox(height: 10),
      pw.Text(
        'To Branch Address: ${location.address['street']}, ${location.address['city']}, ${location.address['state']}, ${location.address['country']}, Zip: ${location.address['zip']}',
        style: pw.TextStyle(
          fontSize: 10,
          color: textColor,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
      pw.SizedBox(height: 10),

      // Product Table
      pw.TableHelper.fromTextArray(
        context: context,
        border: pw.TableBorder.all(color: textColor, width: 1),
        headerStyle: pw.TextStyle(
          color: textColor,
          fontSize: 8,
          fontWeight: pw.FontWeight.bold,
        ),
        cellStyle: pw.TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: pw.FontWeight.bold,
        ),
        headerDecoration: const pw.BoxDecoration(color: PdfColors.white),
        headers: [
          'Model',
          'Qty',
          'Expected Unit Cost Price()',
          'Total Expected Cost()',
        ],
        data: draft.orderedItems.map((item) {
          final String productModel = products
              .firstWhere(
                (product) => product.id == item.productId,
                orElse: () => Product.empty(),
              )
              .skuBase;
          return [
            productModel == '' ? 'N/A' : productModel,
            item.qtyOrdered.toString(),
            item.unitCostAtOrder.toStringAsFixed(0),
            item.expectedTotal.toStringAsFixed(0),
          ];
        }).toList(),
        columnWidths: {
          0: const pw.FlexColumnWidth(3),
          1: const pw.FlexColumnWidth(0.8),
          2: const pw.FlexColumnWidth(1.5),
          4: const pw.FlexColumnWidth(1.5),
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
                  'Grand Total Expected Cost ()',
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
                  draft.purchase.grandExpectedTotal.toStringAsFixed(2),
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

      pw.Spacer(),

      pw.SizedBox(height: 50),

      // Signature Section
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          pw.Text(
            'Signed: Management',
            style: pw.TextStyle(color: textColor, fontSize: 12),
          ),
        ],
      ),

      pw.SizedBox(height: 20),

      pw.Text(
        draft.purchase.notes ?? '',
        style: pw.TextStyle(
          fontSize: 10,
          color: textColor,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    ],
  );
}

double calculateTotalCost(List<SoldItem> items) {
  double total = 0;
  for (var item in items) {
    total +=
        item.quantity *
        (item.unitPrice - (item.discount / 100 * item.unitPrice));
  }
  return total;
}
