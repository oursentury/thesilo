import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thesilo/data_services/return_outward/return_outward_model.dart';

class ReturnOutwardHelper {
  static final placeHolderReturn = StateProvider<ReturnOutward>((ref) => ReturnOutward.empty());
}
