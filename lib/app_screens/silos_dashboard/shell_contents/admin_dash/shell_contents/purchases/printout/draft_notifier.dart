import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thesilo/data_services/purchases/purchase_model.dart';
import 'package:thesilo/data_services/purchases/purchased_items.dart';

class OrderDraft {
  PurchaseOrder purchase;
  List<PurchaseOrderItem> orderedItems;

  OrderDraft({required this.purchase, required this.orderedItems});

  factory OrderDraft.newDraft() {
    return OrderDraft(purchase: PurchaseOrder.empty(), orderedItems: []);
  }
}

class OrderDraftNotifier extends ChangeNotifier {
  OrderDraft _draft = OrderDraft.newDraft();

  OrderDraft get draft => _draft;

  void updateDraft(PurchaseOrder purchase, List<PurchaseOrderItem> orderedItems) {
    _draft = OrderDraft(purchase: purchase, orderedItems: orderedItems);
    notifyListeners();
  }

  void clearDraft() {
    _draft = OrderDraft.newDraft();
    notifyListeners();
  }

  void notifyListeningWidgets() {
    notifyListeners();
  }
}

final orderDraftNotifier = ChangeNotifierProvider((ref) => OrderDraftNotifier());
