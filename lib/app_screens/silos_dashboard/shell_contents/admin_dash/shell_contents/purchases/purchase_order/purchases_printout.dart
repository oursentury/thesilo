import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:thesilo/data_services/purchases/purchase_model.dart';
import 'package:thesilo/data_services/suppliers/supplier_model.dart';
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/shared_resources.dart';

List<pw.Widget> buildPurchasesPrintoutBody(
  pw.Context context,
  List<PurchaseOrder> purchases,
  List<Supplier> suppliers,
  List<Location> locations,
) {
  final formatter = NumberFormat.currency(
    locale: 'en_US',
    symbol: '${SharedResources.managerCompanySetting!.reportingCurrency} ',
  );
  const textColor = PdfColor.fromInt(0xFF2D2A6E);

  return [
    // Header
    pw.Container(
      width: double.infinity,
      alignment: pw.Alignment.center,
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Text(
        'PURCHASE ORDERS REPORT AS AT ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}',
        style: pw.TextStyle(
          color: textColor,
          fontSize: 9,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    ),
    pw.Divider(color: textColor, thickness: 1),
    pw.SizedBox(height: 10),

    // Purchases Table
    pw.TableHelper.fromTextArray(
      context: context,
      border: pw.TableBorder.all(color: textColor, width: 0.5),
      headerStyle: pw.TextStyle(
        color: textColor,
        fontSize: 7,
        fontWeight: pw.FontWeight.bold,
      ),
      cellStyle: pw.TextStyle(
        color: textColor,
        fontSize: 7,
      ),
      headers: [
        'Order #',
        'Invoice #',
        'Supplier',
        'Target Location',
        'Status',
        'Ordered At',
        'Received At',
        'Total Cost',
      ],
      data: purchases.map((purchase) {
        final orderNumber = purchase.orderNumber;
        final invoiceNumber = purchase.invoiceNumber ?? 'N/A';
        final supplier = suppliers
            .firstWhere(
              (s) => s.id == purchase.supplierId,
              orElse: () => Supplier.empty(),
            )
            .name;
        final location = locations
            .firstWhere(
              (l) => l.id == purchase.targetLocationId,
              orElse: () => Location.empty(),
            )
            .name;
        final status = purchase.status.value;
        final orderedAt = DateFormat('dd/MM/yyyy').format(purchase.orderedAt);
        final receivedAt = purchase.receivedAt != null
            ? DateFormat('dd/MM/yyyy').format(purchase.receivedAt!)
            : 'N/A';
        final totalCost = formatter.format(purchase.grandActualTotal);

        return [
          orderNumber,
          invoiceNumber,
          supplier,
          location,
          status,
          orderedAt,
          receivedAt,
          totalCost,
        ];
      }).toList(),
      columnWidths: {
        0: const pw.FlexColumnWidth(2),
        1: const pw.FlexColumnWidth(2),
        2: const pw.FlexColumnWidth(2.5),
        3: const pw.FlexColumnWidth(2),
        4: const pw.FlexColumnWidth(1.5),
        5: const pw.FlexColumnWidth(1.5),
        6: const pw.FlexColumnWidth(1.5),
        7: const pw.FlexColumnWidth(2),
      },
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerLeft,
        2: pw.Alignment.centerLeft,
        3: pw.Alignment.centerLeft,
        4: pw.Alignment.center,
        5: pw.Alignment.center,
        6: pw.Alignment.center,
        7: pw.Alignment.centerRight,
      },
    ),

    // Footer Summary
    pw.SizedBox(height: 10),
    pw.Table(
      border: pw.TableBorder.all(color: textColor, width: 1),
      children: [
        pw.TableRow(
          children: [
            pw.Container(
              alignment: pw.Alignment.center,
              padding: const pw.EdgeInsets.all(4),
              child: pw.Text(
                'Total Purchase Orders',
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
                purchases.length.toString(),
                style: pw.TextStyle(
                  fontSize: 8,
                  color: textColor,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        pw.TableRow(
          children: [
            pw.Container(
              alignment: pw.Alignment.center,
              padding: const pw.EdgeInsets.all(4),
              child: pw.Text(
                'Total Purchase Value',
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
                formatter.format(calculateTotalPurchaseValue(purchases)),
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

double calculateTotalPurchaseValue(List<PurchaseOrder> purchases) {
  return purchases.fold(0.0, (sum, purchase) => sum + purchase.grandActualTotal);
}
