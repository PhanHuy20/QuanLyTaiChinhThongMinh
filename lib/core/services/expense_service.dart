import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/models/expense_model.dart';
import '../../core/constants/app_constants.dart';

class ExpenseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> addExpense(ExpenseModel expense) async {
    try {
      await _firestore
          .collection(AppConstants.expensesCollection)
          .add(expense.toFirestore());
    } catch (e) {
      throw 'Không thể thêm chi tiêu: $e';
    }
  }

  Future<void> updateExpense(ExpenseModel expense) async {
    try {
      await _firestore
          .collection(AppConstants.expensesCollection)
          .doc(expense.id)
          .update(expense.toFirestore());
    } catch (e) {
      throw 'Không thể cập nhật chi tiêu: $e';
    }
  }

  Future<void> deleteExpense(String expenseId) async {
    try {
      await _firestore
          .collection(AppConstants.expensesCollection)
          .doc(expenseId)
          .delete();
    } catch (e) {
      throw 'Không thể xóa chi tiêu: $e';
    }
  }

  Stream<List<ExpenseModel>> getExpenses(String userId) {
    return _firestore
        .collection(AppConstants.expensesCollection)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          List<ExpenseModel> expenses = snapshot.docs
              .map((doc) => ExpenseModel.fromFirestore(doc))
              .toList();

          expenses.sort(
            (a, b) => (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0)),
          );
          return expenses;
        });
  }

  Stream<List<ExpenseModel>> getExpensesByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) {
    return _firestore
        .collection(AppConstants.expensesCollection)
        .where('userId', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: startDate)
        .where('date', isLessThanOrEqualTo: endDate)
        .snapshots()
        .map((snapshot) {
          List<ExpenseModel> expenses = snapshot.docs
              .map((doc) => ExpenseModel.fromFirestore(doc))
              .toList();

          expenses.sort(
            (a, b) => (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0)),
          );
          return expenses;
        });
  }

  Stream<List<ExpenseModel>> getExpensesByCategory(
    String userId,
    String categoryId,
  ) {
    return _firestore
        .collection(AppConstants.expensesCollection)
        .where('userId', isEqualTo: userId)
        .where('categoryId', isEqualTo: categoryId)
        .snapshots()
        .map((snapshot) {
          List<ExpenseModel> expenses = snapshot.docs
              .map((doc) => ExpenseModel.fromFirestore(doc))
              .toList();

          expenses.sort(
            (a, b) => (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0)),
          );
          return expenses;
        });
  }

  Future<double> getTotalExpenseAmount(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(AppConstants.expensesCollection)
          .where('userId', isEqualTo: userId)
          .where('date', isGreaterThanOrEqualTo: startDate)
          .where('date', isLessThanOrEqualTo: endDate)
          .get();

      double total = 0;
      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        total += (data['amount'] ?? 0).toDouble();
      }
      return total;
    } catch (e) {
      throw 'Không thể tính tổng chi tiêu: $e';
    }
  }

  Future<Map<String, double>> getExpenseStatsByCategory(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(AppConstants.expensesCollection)
          .where('userId', isEqualTo: userId)
          .where('date', isGreaterThanOrEqualTo: startDate)
          .where('date', isLessThanOrEqualTo: endDate)
          .get();

      Map<String, double> categoryStats = {};
      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        String categoryName = data['categoryName'] ?? 'Khác';
        double amount = (data['amount'] ?? 0).toDouble();

        categoryStats[categoryName] =
            (categoryStats[categoryName] ?? 0) + amount;
      }
      return categoryStats;
    } catch (e) {
      throw 'Không thể lấy thống kê chi tiêu: $e';
    }
  }

  Stream<List<ExpenseModel>> searchExpenses(String userId, String query) {
    if (query.isEmpty) {
      return getExpenses(userId);
    }

    return _firestore
        .collection(AppConstants.expensesCollection)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          List<ExpenseModel> allExpenses = snapshot.docs
              .map((doc) => ExpenseModel.fromFirestore(doc))
              .toList();

          List<ExpenseModel> filteredExpenses = allExpenses
              .where(
                (expense) =>
                    (expense.title?.toLowerCase().contains(
                          query.toLowerCase(),
                        ) ??
                        false) ||
                    (expense.description?.toLowerCase().contains(
                          query.toLowerCase(),
                        ) ??
                        false) ||
                    (expense.categoryName?.toLowerCase().contains(
                          query.toLowerCase(),
                        ) ??
                        false),
              )
              .toList();

          filteredExpenses.sort(
            (a, b) => (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0)),
          );
          return filteredExpenses;
        });
  }
}
