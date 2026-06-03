import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/data_services/product_footprint/product_footprint_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/data_services/user_profiles/profile_model.dart';

// Change return type to List<pw.Widget>
List<pw.Widget> buildFootprintBody(
  pw.Context context,
  Product product,
  Location location,
  List<ProductFootprint> items,
  List<UserProfile> operators,
) {
  const textColor = PdfColor.fromInt(0xFF2D2A6E);

  return [
    // 1. Top Status Bar - Now a direct child of the MultiPage list
    pw.Container(
      width: double.infinity,
      alignment: pw.Alignment.center,
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Text(
        '${location.name}: ${product.name} FOOTPRINT AS AT ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}',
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
      headers: ['Description', 'Operator', 'Operation Type', 'Qty Before', 'Qty Change', 'Qty After', 'Timestamp'],
      data: items.map((item) {

        final String operatorName = operators.firstWhere(
          (op) => op.id == item.actorId,
          orElse: () => UserProfile.empty(),
        ).fullName ?? 'Unknown Operator';


        // 2. Extract values with high-visibility fallbacks
        final String name = product.name.isEmpty ? 'MISSING NAME (${item.productId})' : product.name;
        final String operator = operatorName;
        final String type = item.operationType;
        final String qtyBefore = item.quantityBefore.toString();
        final String qtyChange = item.quantityChange.toString();
        final String qtyAfter = item.quantityAfter.toString();
        final String timestamp = DateFormat.yMMMMd().format(item.createdAt);

        return [name, operator, type, qtyBefore, qtyChange, qtyAfter, timestamp];
      }).toList(),
      columnWidths: {
        0: const pw.FlexColumnWidth(3),
        1: const pw.FlexColumnWidth(2),
        2: const pw.FlexColumnWidth(1.5),
        3: const pw.FlexColumnWidth(1),
        4: const pw.FlexColumnWidth(1),
        5: const pw.FlexColumnWidth(1),
        6: const pw.FlexColumnWidth(1.5),
      },
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.center,
        2: pw.Alignment.center,
        3: pw.Alignment.center,
        4: pw.Alignment.center,
        5: pw.Alignment.center,
        6: pw.Alignment.centerRight,
      },
    ),
  ];
}
