import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:thesilo/data_services/product_sales/sale_header/sale_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/shared_resources.dart';

List<pw.Widget> buildSalesPrintoutBody(
  pw.Context context,
  List<Sale> sales,
  List<Product> products,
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
        '${SharedResources.managerLocation?.name ?? "LOCATION"} SALES REPORT AS AT ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}',
        style: pw.TextStyle(
          color: textColor,
          fontSize: 9,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    ),
    pw.Divider(color: textColor, thickness: 1),
    pw.SizedBox(height: 10),

    // Sales Table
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
        'Invoice #',
        'Customer',
        'Date',
        'Items',
        'Subtotal',
        'Tax',
        'Total',
      ],
      data: sales.map((sale) {
        final invoiceNumber = sale.invoiceNumber;
        final customerName = sale.customerNameSnapshot;
        final date = DateFormat('dd/MM/yyyy').format(sale.invoiceDate);
        final itemCount = sale.items.length.toString();
        final subtotal = formatter.format(sale.totalSubtotal);
        final tax = formatter.format(sale.totalTax);
        final total = formatter.format(sale.grandTotal);

        return [invoiceNumber, customerName, date, itemCount, subtotal, tax, total];
      }).toList(),
      columnWidths: {
        0: const pw.FlexColumnWidth(2),
        1: const pw.FlexColumnWidth(2.5),
        2: const pw.FlexColumnWidth(1.5),
        3: const pw.FlexColumnWidth(1),
        4: const pw.FlexColumnWidth(1.5),
        5: const pw.FlexColumnWidth(1.5),
        6: const pw.FlexColumnWidth(1.5),
      },
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerLeft,
        2: pw.Alignment.center,
        3: pw.Alignment.center,
        4: pw.Alignment.centerRight,
        5: pw.Alignment.centerRight,
        6: pw.Alignment.centerRight,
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
                'Total Sales Count',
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
                sales.length.toString(),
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
                'Total Revenue',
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
                formatter.format(calculateTotalRevenue(sales)),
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

double calculateTotalRevenue(List<Sale> sales) {
  return sales.fold(0.0, (sum, sale) => sum + sale.grandTotal);
}
