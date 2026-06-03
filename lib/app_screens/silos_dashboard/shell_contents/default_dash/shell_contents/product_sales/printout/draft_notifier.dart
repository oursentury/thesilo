import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thesilo/data_services/product_sales/sale_header/sale_model.dart';
import 'package:thesilo/data_services/product_sales/sold_items/sold_item_model.dart';

class InvoiceDraft {
  Sale sale;
  List<SoldItem> soldItems;

  InvoiceDraft({required this.sale, required this.soldItems});

  factory InvoiceDraft.newDraft() {
    return InvoiceDraft(sale: Sale.empty(), soldItems: []);
  }
}

class InvoiceDraftNotifier extends ChangeNotifier {
  InvoiceDraft _draft = InvoiceDraft.newDraft();

  InvoiceDraft get draft => _draft;

  void updateDraft(Sale sale, List<SoldItem> soldItems) {
    _draft = InvoiceDraft(sale: sale, soldItems: soldItems);
    notifyListeners();
  }

  void clearDraft() {
    _draft = InvoiceDraft.newDraft();
    notifyListeners();
  }

  void notifyListeningWidgets() {
    notifyListeners();
  }
}

final invoiceDraftProvider = ChangeNotifierProvider((ref) => InvoiceDraftNotifier());
