import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thesilo/data_services/transfers/transfer_models/pending_transfer_model.dart';
import 'package:thesilo/data_services/transfers/transferred_item.dart';

class TransferNoteDraft {
  PendingTransfer pendingTransfer;
  List<TransferredItem> transferredItems;

  TransferNoteDraft({required this.pendingTransfer, required this.transferredItems});

  factory TransferNoteDraft.newDraft() {
    return TransferNoteDraft(pendingTransfer: PendingTransfer.empty(), transferredItems: []);
  }
}

class TransferNoteDraftNotifier extends ChangeNotifier {
  TransferNoteDraft _draft = TransferNoteDraft.newDraft();

  TransferNoteDraft get draft => _draft;

  void updateDraft(PendingTransfer pendingTransfer, List<TransferredItem> transferredItems) {
    _draft = TransferNoteDraft(pendingTransfer: pendingTransfer, transferredItems: transferredItems);
    notifyListeners();
  }

  void clearDraft() {
    _draft = TransferNoteDraft.newDraft();
    notifyListeners();
  }

  void notifyListeningWidgets() {
    notifyListeners();
  }
}

final transferNoteDraftProvider = ChangeNotifierProvider((ref) => TransferNoteDraftNotifier());
