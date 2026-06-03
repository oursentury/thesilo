import 'package:thesilo/data_services/categories/category_model.dart';

class StockAvailableHelper {
  static List<String> getDescendantIds(String parentId, List<ProductCategory> allCategories) {
    List<String> ids = [parentId];
    for (var category in allCategories.where((c) => c.parentId == parentId)) {
      ids.addAll(getDescendantIds(category.id, allCategories));
    }
    return ids;
  }
}
