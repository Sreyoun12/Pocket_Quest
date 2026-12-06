import '../model/category.dart';

class CategoryService {
  final List<Category> categories = [];
  // Add category
  void addCategory({
    required int? categoryId,
    required String categoryName,
  }) {
    if (categoryId != null &&
        _findCategoryOrNull(categoryId) != null) {
      throw Exception('Category already exists!');
    }
    if (categoryName.trim().isEmpty) {
      throw Exception('Category name cannot be empty!');
    }

    categories.add(
      Category(
        id: categoryId,
        name: categoryName.trim(),
      ),
    );
  }

  // Remove category
  void removeCategory({required int categoryId}) {
    Category? category = _findCategoryOrNull(categoryId);
    if (category == null) {
      throw Exception('Category not found!');
    }
    categories.remove(category);
  }

  // Update category
  void updateCategory({
    required int categoryId,
    required String newCategoryName,
  }) {
    Category? category = _findCategoryOrNull(categoryId);
    if (category == null) {
      throw Exception('Category not found!');
    }
    if (newCategoryName.trim().isEmpty) {
      throw Exception('Category name cannot be empty!');
    }

    category.name = newCategoryName.trim();
  }

  // View all categories
  List<Category> viewAllCategories() {
    return List.unmodifiable(categories);
  }

  // Helper: Find category
  Category? _findCategoryOrNull(int? categoryId) {
    for (Category category in categories) {
      if (category.id == categoryId) {
        return category;
      }
    }
    return null;
  }
}