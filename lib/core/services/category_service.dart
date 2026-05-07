import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/models/category_model.dart';
import '../../core/constants/app_constants.dart';

class CategoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<CategoryModel>> getCategories(String userId) async {
    try {
      QuerySnapshot userCategoriesSnapshot = await _firestore
          .collection(AppConstants.categoriesCollection)
          .where('userId', isEqualTo: userId)
          .get();

      List<CategoryModel> categories = [];

      for (var doc in userCategoriesSnapshot.docs) {
        categories.add(
          CategoryModel.fromMap(doc.data() as Map<String, dynamic>, doc.id),
        );
      }

      for (var defaultCategory in AppConstants.defaultCategories) {
        categories.add(
          CategoryModel(
            id: 'default_${defaultCategory['name']}',
            name: defaultCategory['name'],
            icon: defaultCategory['icon'],
            color: defaultCategory['color'],
            isDefault: true,
          ),
        );
      }

      return categories;
    } catch (e) {
      throw 'Không thể lấy danh sách danh mục: $e';
    }
  }

  Future<void> addCategory(CategoryModel category) async {
    try {
      await _firestore
          .collection(AppConstants.categoriesCollection)
          .add(category.toMap());
    } catch (e) {
      throw 'Không thể thêm danh mục: $e';
    }
  }

  Future<void> updateCategory(CategoryModel category) async {
    try {
      await _firestore
          .collection(AppConstants.categoriesCollection)
          .doc(category.id)
          .update(category.toMap());
    } catch (e) {
      throw 'Không thể cập nhật danh mục: $e';
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    try {
      await _firestore
          .collection(AppConstants.categoriesCollection)
          .doc(categoryId)
          .delete();
    } catch (e) {
      throw 'Không thể xóa danh mục: $e';
    }
  }

  Future<CategoryModel?> getCategoryById(String categoryId) async {
    try {
      if (categoryId.startsWith('default_')) {
        String categoryName = categoryId.replaceFirst('default_', '');
        for (var defaultCategory in AppConstants.defaultCategories) {
          if (defaultCategory['name'] == categoryName) {
            return CategoryModel(
              id: categoryId,
              name: defaultCategory['name'],
              icon: defaultCategory['icon'],
              color: defaultCategory['color'],
              isDefault: true,
            );
          }
        }
        return null;
      } else {
        DocumentSnapshot doc = await _firestore
            .collection(AppConstants.categoriesCollection)
            .doc(categoryId)
            .get();

        if (doc.exists) {
          return CategoryModel.fromMap(
            doc.data() as Map<String, dynamic>,
            doc.id,
          );
        }
        return null;
      }
    } catch (e) {
      throw 'Không thể lấy thông tin danh mục: $e';
    }
  }

  Future<bool> isCategoryNameExists(String userId, String categoryName) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(AppConstants.categoriesCollection)
          .where('userId', isEqualTo: userId)
          .where('name', isEqualTo: categoryName)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      throw 'Không thể kiểm tra tên danh mục: $e';
    }
  }
}
