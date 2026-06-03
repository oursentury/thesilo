import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thesilo/data_services/return_inward/return_inward_model.dart';

class ReturnHelper {
  static final placeHolderReturn = StateProvider<ReturnInward>((ref) => ReturnInward.empty());
}
