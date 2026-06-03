import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:thesilo/data_services/transfers/transfer_models/stock_transfer_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/data_services/user_profiles/profile_model.dart';
import 'package:thesilo/shared_resources.dart';

List<pw.Widget> buildTransfersPrintoutBody(
  pw.Context context,
  List<StockTransfer> transfers,
  List<Product> products,
  List<Location> locations,
  List<UserProfile> profiles,
) {
  const textColor = PdfColor.fromInt(0xFF2D2A6E);

  return [
    // Header
    pw.Container(
      width: double.infinity,
      alignment: pw.Alignment.center,
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Text(
        '${SharedResources.managerLocation?.name ?? "LOCATION"} STOCK TRANSFERS REPORT AS AT ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}',
        style: pw.TextStyle(
          color: textColor,
          fontSize: 9,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    ),
    pw.Divider(color: textColor, thickness: 1),
    pw.SizedBox(height: 10),

    // Transfers Table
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
        'Transfer #',
        'From Branch',
        'To Branch',
        'Created By',
        'Approved By',
        'Items',
        'Completed At',
      ],
      data: transfers.map((transfer) {
        final transferNumber = transfer.transferNumber;
        final fromBranch = locations
            .firstWhere(
              (l) => l.id == transfer.fromBranchId,
              orElse: () => Location.empty(),
            )
            .name;
        final toBranch = locations
            .firstWhere(
              (l) => l.id == transfer.toBranchId,
              orElse: () => Location.empty(),
            )
            .name;
        final sender = profiles
            .firstWhere(
              (p) => p.id == transfer.senderId,
              orElse: () => UserProfile.empty(),
            )
            .fullName ?? 'Unknown';
        final receiver = profiles
            .firstWhere(
              (p) => p.id == transfer.receiverId,
              orElse: () => UserProfile.empty(),
            )
            .fullName ?? 'Unknown';
        final itemCount = transfer.items.length.toString();
        final completedAt = DateFormat('dd/MM/yyyy HH:mm').format(transfer.completedAt);

        return [
          transferNumber,
          fromBranch,
          toBranch,
          sender,
          receiver,
          itemCount,
          completedAt,
        ];
      }).toList(),
      columnWidths: {
        0: const pw.FlexColumnWidth(2),
        1: const pw.FlexColumnWidth(2),
        2: const pw.FlexColumnWidth(2),
        3: const pw.FlexColumnWidth(2),
        4: const pw.FlexColumnWidth(2),
        5: const pw.FlexColumnWidth(1),
        6: const pw.FlexColumnWidth(2),
      },
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerLeft,
        2: pw.Alignment.centerLeft,
        3: pw.Alignment.centerLeft,
        4: pw.Alignment.centerLeft,
        5: pw.Alignment.center,
        6: pw.Alignment.center,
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
                'Total Transfers',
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
                transfers.length.toString(),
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
                'Total Items Transferred',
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
                calculateTotalItemsTransferred(transfers).toString(),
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

int calculateTotalItemsTransferred(List<StockTransfer> transfers) {
  return transfers.fold(0, (sum, transfer) => sum + transfer.items.length);
}
