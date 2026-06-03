import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/pending_transfers/printout/draft_notifier.dart';
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/data_services/transfers/transferred_item.dart';
import 'package:thesilo/shared_resources.dart';

pw.Widget buildTransferNoteBody(
  pw.Context context,
  String copyTitle,
  List<Product> products,
  List<Location> locations,
  TransferNoteDraft draft,
) {
  const primaryColor = PdfColor.fromInt(
    0xFFD919FF,
  ); // That pink/magenta from your design
  const textColor = PdfColor.fromInt(0xFF2D2A6E); // The dark blue/purple text

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      // Top Status Bar
      pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.symmetric(vertical: 4),
        child: pw.Text(
          'DISPATCH: $copyTitle :: ${draft.pendingTransfer.transferNumber} :: ${DateFormat('yyyy-MM-dd HH:MM').format(DateTime.now())} :: PENDING',
          style: pw.TextStyle(
            color: textColor,
            fontSize: 8,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ),
      pw.Divider(color: textColor),
      pw.SizedBox(height: 10),
      pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          SharedResources.managerCompany!.name,
          style: pw.TextStyle(
            color: primaryColor,
            fontSize: 8,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ),
      pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          'Company Email: ${SharedResources.managerCompany!.businessEmail}',
          style: pw.TextStyle(
            fontSize: 8,
            color: textColor,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ),
      pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          'Head Quarters: No. ${SharedResources.managerCompany!.address['building_number']}, ${SharedResources.managerCompany!.address['address_line']}, Zip: ${SharedResources.managerCompany!.address['zip_code']}',
          style: pw.TextStyle(
            fontSize: 8,
            color: textColor,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ),
      pw.SizedBox(height: 10),
      pw.Text(
        'From: ${SharedResources.managerLocation!.address['street']}, ${SharedResources.managerLocation!.address['city']}, ${SharedResources.managerLocation!.address['state']}, ${SharedResources.managerLocation!.address['country']}, Zip: ${SharedResources.managerLocation!.address['zip']}',
        style: pw.TextStyle(
          fontSize: 8,
          color: textColor,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
      pw.Text(
        'To: ${locations.firstWhere((i) => i.id == draft.pendingTransfer.toBranchId, orElse: () => Location.empty()).address['street']}, ${locations.firstWhere((i) => i.id == draft.pendingTransfer.toBranchId, orElse: () => Location.empty()).address['city']}, ${locations.firstWhere((i) => i.id == draft.pendingTransfer.toBranchId, orElse: () => Location.empty()).address['state']}, ${locations.firstWhere((i) => i.id == draft.pendingTransfer.toBranchId, orElse: () => Location.empty()).address['country']}, Zip: ${locations.firstWhere((i) => i.id == draft.pendingTransfer.toBranchId, orElse: () => Location.empty()).address['zip']}',
        style: pw.TextStyle(
          fontSize: 8,
          color: textColor,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
      pw.Text(
        'Stock Officer: ${SharedResources.managerProfile!.fullName}',
        style: pw.TextStyle(
          fontSize: 8,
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
          fontSize: 8,
          fontWeight: pw.FontWeight.bold,
        ),
        headerDecoration: const pw.BoxDecoration(color: PdfColors.white),
        headers: [
          'Description',
          'Qty',
          'Item Status'
        ],
        data: draft.transferredItems.map((item) {
          final String productModel = products
              .firstWhere(
                (product) => product.id == item.productId,
                orElse: () => Product.empty(),
              )
              .name;
          return [
            productModel == '' ? 'N/A' : productModel,
            item.quantity.toString(),
            item.itemStatus.toString(),
          ];
        }).toList(),
        columnWidths: {
          0: const pw.FlexColumnWidth(3),
          1: const pw.FlexColumnWidth(0.8),
          2: const pw.FlexColumnWidth(1.5),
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
                  'Total Quantity Transferred',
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
                  calculateTotalQuantity(draft.transferredItems).toStringAsFixed(2),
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
      pw.Text(
        'Dispatcher Information: ${draft.pendingTransfer.metadata['dispatcher']}; Phone: ${draft.pendingTransfer.metadata['dispatcher_phone'] ?? "Phone N/A"}; Vehicle number:  ${draft.pendingTransfer.metadata['vehicle_number'] ?? "Vehicle N/A"}',
        style: pw.TextStyle(
          fontSize: 8,
          color: textColor,
          fontWeight: pw.FontWeight.bold,
        ),
      ),

      pw.SizedBox(height: 50),

      // Signature Section
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          _signatureBox('Recipient Sign', primaryColor, textColor),
          pw.Text(
            'Stamp',
            style: pw.TextStyle(color: PdfColors.grey400, fontSize: 12),
          ),
          _signatureBox('Stock Officer Sign', primaryColor, textColor),
        ],
      ),

      pw.SizedBox(height: 20),

      pw.Text(
        '${draft.pendingTransfer.metadata['additional_notes'] ?? ''}',
        style: pw.TextStyle(
          fontSize: 8,
          color: textColor,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    ],
  );
}

pw.Widget _signatureBox(String label, PdfColor lineCol, PdfColor textCol) {
  return pw.Column(
    children: [
      pw.Container(width: 80, height: 1, color: lineCol),
      pw.SizedBox(height: 4),
      pw.Text(
        label,
        style: pw.TextStyle(
          color: textCol,
          fontSize: 8,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    ],
  );
}

double calculateTotalQuantity(List<TransferredItem> items) {
  double total = 0;
  for (var item in items) {
    total += item.quantity;
  }
  return total;
}
