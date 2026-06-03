import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/product_sales/printout/draft_notifier.dart';
import 'package:thesilo/data_services/product_sales/sold_items/sold_item_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/helper_functions/miscellaneous.dart';
import 'package:thesilo/shared_resources.dart';

pw.Widget buildInvoiceBody(
  pw.Context context,
  String copyTitle,
  List<Product> products,
  InvoiceDraft draft,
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
          '${(draft.sale.status == InvoiceClass.proforma.label || draft.sale.status == InvoiceClass.suppliedOnCredit.label) ? 'INVOICE' : 'RECEIPT'}: $copyTitle :: ${draft.sale.invoiceNumber} :: ${draft.sale.invoiceDate} :: ${draft.sale.dueDate} :: ${draft.sale.status}',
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
        alignment: pw.Alignment.centerLeft,
        child: pw.Text(
          SharedResources.managerLocation!.dba ?? SharedResources.managerCompany!.name,
          style: pw.TextStyle(
            color: primaryColor,
            fontSize: 8,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ),
      pw.SizedBox(height: 10),
      pw.Text(
        'Branch Address: ${SharedResources.managerLocation!.address['street']}, ${SharedResources.managerLocation!.address['city']}, ${SharedResources.managerLocation!.address['state']}, ${SharedResources.managerLocation!.address['country']}, Zip: ${SharedResources.managerLocation!.address['zip']}, Phone: ${SharedResources.managerLocation!.address['phone']}',
        style: pw.TextStyle(
          fontSize: 8,
          color: textColor,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
      pw.Text(
        'Cashier: ${SharedResources.managerProfile!.fullName}',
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
        cellAlignments: {
          0: pw.Alignment.centerLeft,
          1: pw.Alignment.centerRight,
          2: pw.Alignment.centerRight,
          3: pw.Alignment.centerRight,
          4: pw.Alignment.centerRight,
        },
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
          'Unit Cost Price(${draft.sale.currency})',
          'Discount(%)',
          'Total Cost(${draft.sale.currency})',
        ],
        data: draft.soldItems.map((item) {
          final String productModel = products
              .firstWhere(
                (product) => product.id == item.productId,
                orElse: () => Product.empty(),
              )
              .name;
          return [
            productModel == '' ? 'N/A' : productModel,
            item.quantity.toString(),
            item.unitPrice.toStringAsFixed(0),
            item.discount.toString(),
            (item.quantity *
                    (item.unitPrice - (item.discount / 100 * item.unitPrice)))
                .toStringAsFixed(0),
          ];
        }).toList(),
        columnWidths: {
          0: const pw.FlexColumnWidth(3),
          1: const pw.FlexColumnWidth(0.8),
          2: const pw.FlexColumnWidth(1.5),
          3: const pw.FlexColumnWidth(1),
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
                  'Total Cost (${draft.sale.currency})',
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
                  calculateTotalCost(draft.soldItems).toStringAsFixed(2),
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
        'Customer Information: ${draft.sale.customerNameSnapshot}; ${draft.sale.customerPhoneSnapshot ?? "Phone N/A"}; ${draft.sale.customerEmailSnapshot ?? "Email N/A"}; ${draft.sale.customerAddressSnapshot}',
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
          _signatureBox('Customer Sign', primaryColor, textColor),
          pw.Text(
            'Stamp',
            style: pw.TextStyle(color: PdfColors.grey400, fontSize: 12),
          ),
          _signatureBox('Cashier Sign', primaryColor, textColor),
        ],
      ),

      pw.SizedBox(height: 20),

      pw.Align(
        alignment: pw.Alignment.center,
        child: pw.Text(
          textAlign: pw.TextAlign.center,
          '${draft.sale.metadata['additional_notes'] ?? ''}',
          style: pw.TextStyle(
            fontSize: 8,
            color: textColor,
            fontWeight: pw.FontWeight.bold,
          ),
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

double calculateTotalCost(List<SoldItem> items) {
  double total = 0;
  for (var item in items) {
    total +=
        item.quantity *
        (item.unitPrice - (item.discount / 100 * item.unitPrice));
  }
  return total;
}
