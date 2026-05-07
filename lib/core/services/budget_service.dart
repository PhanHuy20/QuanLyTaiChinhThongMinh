import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/models/budget_model.dart';
import '../../core/constants/app_constants.dart';

class BudgetService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> addBudget(BudgetModel budget) async {
    try {
      await _firestore
          .collection(AppConstants.budgetsCollection)
          .add(budget.toFirestore());
    } catch (e) {
      throw 'Không thể thêm ngân sách: $e';
    }
  }

  Future<void> addMonthlyBudget(BudgetModel budget) async {
    try {
      await _firestore
          .collection(AppConstants.budgetsCollection)
          .add(budget.toFirestore());
    } catch (e) {
      throw 'Không thể thêm ngân sách tháng: $e';
    }
  }

  Future<void> updateBudget(BudgetModel budget) async {
    try {
      await _firestore
          .collection(AppConstants.budgetsCollection)
          .doc(budget.id)
          .update(budget.toFirestore());
    } catch (e) {
      throw 'Không thể cập nhật ngân sách: $e';
    }
  }

  Future<void> deleteBudget(String budgetId) async {
    try {
      await _firestore
          .collection(AppConstants.budgetsCollection)
          .doc(budgetId)
          .delete();
    } catch (e) {
      throw 'Không thể xóa ngân sách: $e';
    }
  }

  Stream<List<BudgetModel>> getActiveBudgets(String userId) {
    return _firestore
        .collection(AppConstants.budgetsCollection)
        .where('userId', isEqualTo: userId)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
          List<BudgetModel> budgets = snapshot.docs
              .map((doc) => BudgetModel.fromFirestore(doc))
              .toList();

          budgets.sort(
            (a, b) => (b.createdAt ?? DateTime(0)).compareTo(
              a.createdAt ?? DateTime(0),
            ),
          );
          return budgets;
        });
  }

  Stream<List<BudgetModel>> getAllBudgets(String userId) {
    return _firestore
        .collection(AppConstants.budgetsCollection)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          List<BudgetModel> budgets = snapshot.docs
              .map((doc) => BudgetModel.fromFirestore(doc))
              .toList();

          budgets.sort(
            (a, b) => (b.createdAt ?? DateTime(0)).compareTo(
              a.createdAt ?? DateTime(0),
            ),
          );
          return budgets;
        });
  }

  Future<BudgetModel?> getMonthlyBudget(String userId, DateTime month) async {
    try {
      final monthKey = DateTime(month.year, month.month, 1);

      final querySnapshot = await _firestore
          .collection(AppConstants.budgetsCollection)
          .where('userId', isEqualTo: userId)
          .where('month', isEqualTo: Timestamp.fromDate(monthKey))
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return BudgetModel.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      throw 'Không thể lấy ngân sách tháng: $e';
    }
  }

  Future<BudgetModel?> getCurrentMonthBudget(String userId) async {
    return getMonthlyBudget(userId, DateTime.now());
  }

  Future<void> updateBudgetSpentAmount(
    String userId,
    String categoryId,
    double amount,
  ) async {
    try {
      final currentMonthBudget = await getCurrentMonthBudget(userId);
      if (currentMonthBudget != null) {
        final newSpentAmount = (currentMonthBudget.spentAmount ?? 0) + amount;

        var categoryFound = false;
        final updatedCategoryBudgets =
            (currentMonthBudget.categoryBudgets ?? []).map((cb) {
              if (cb.categoryId == categoryId) {
                categoryFound = true;
                final newCategorySpent = (cb.spentAmount ?? 0) + amount;
                return cb.copyWith(spentAmount: newCategorySpent);
              }
              return cb;
            }).toList();

        if (!categoryFound) {}

        final totalAllocated = updatedCategoryBudgets.fold(
          0.0,
          (total, cb) => total + (cb.allocatedAmount ?? 0),
        );

        final totalSpentByCategory = updatedCategoryBudgets.fold(
          0.0,
          (total, cb) => total + (cb.spentAmount ?? 0),
        );

        final totalAvailable =
            (currentMonthBudget.totalAmount ?? 0) +
            currentMonthBudget.totalAdditionalIncome;
        final updatedSavedAmount =
            totalAvailable -
            totalAllocated -
            (totalSpentByCategory > totalAllocated
                ? totalSpentByCategory - totalAllocated
                : 0);

        final updatedBudget = currentMonthBudget.copyWith(
          spentAmount: newSpentAmount,
          savedAmount: updatedSavedAmount,
          categoryBudgets: updatedCategoryBudgets,
          updatedAt: DateTime.now(),
        );

        await updateBudget(updatedBudget);
      } else {}
    } catch (e) {
      throw 'Không thể cập nhật ngân sách: $e';
    }
  }

  Future<void> reduceBudgetSpentAmount(
    String userId,
    String categoryId,
    double amount,
  ) async {
    try {
      final currentMonthBudget = await getCurrentMonthBudget(userId);
      if (currentMonthBudget != null) {
        final newSpentAmount = (currentMonthBudget.spentAmount ?? 0) - amount;

        final finalSpentAmount = newSpentAmount < 0 ? 0.0 : newSpentAmount;

        final updatedCategoryBudgets =
            (currentMonthBudget.categoryBudgets ?? []).map((cb) {
              if (cb.categoryId == categoryId) {
                final newCategorySpent = (cb.spentAmount ?? 0) - amount;
                final finalCategorySpent = newCategorySpent < 0
                    ? 0.0
                    : newCategorySpent;
                return cb.copyWith(spentAmount: finalCategorySpent);
              }
              return cb;
            }).toList();

        final totalAllocated = updatedCategoryBudgets.fold(
          0.0,
          (total, cb) => total + (cb.allocatedAmount ?? 0),
        );

        final totalSpent = updatedCategoryBudgets.fold(
          0.0,
          (total, cb) => total + (cb.spentAmount ?? 0),
        );

        final newSavedAmount =
            (currentMonthBudget.totalAmount ?? 0) +
            currentMonthBudget.totalAdditionalIncome -
            totalAllocated -
            totalSpent;

        final updatedBudget = currentMonthBudget.copyWith(
          spentAmount: finalSpentAmount,
          savedAmount: newSavedAmount,
          categoryBudgets: updatedCategoryBudgets,
          updatedAt: DateTime.now(),
        );

        await updateBudget(updatedBudget);
      }
    } catch (e) {
      throw 'Không thể cập nhật ngân sách: $e';
    }
  }

  Future<void> updateSpentAmount(String budgetId, double spentAmount) async {
    try {
      await _firestore
          .collection(AppConstants.budgetsCollection)
          .doc(budgetId)
          .update({
            'spentAmount': spentAmount,
            'updatedAt': Timestamp.fromDate(DateTime.now()),
          });
    } catch (e) {
      throw 'Không thể cập nhật số tiền đã chi: $e';
    }
  }

  Future<void> addAdditionalIncome(
    String budgetId,
    AdditionalIncome additionalIncome,
  ) async {
    try {
      final budgetDoc = await _firestore
          .collection(AppConstants.budgetsCollection)
          .doc(budgetId)
          .get();

      if (budgetDoc.exists) {
        final budget = BudgetModel.fromFirestore(budgetDoc);
        final updatedAdditionalIncomes = [
          ...(budget.additionalIncomes ?? []),
          additionalIncome,
        ];

        await _firestore
            .collection(AppConstants.budgetsCollection)
            .doc(budgetId)
            .update({
              'additionalIncomes': updatedAdditionalIncomes
                  .map((ai) => ai.toMap())
                  .toList(),
              'updatedAt': Timestamp.fromDate(DateTime.now()),
            });
      } else {
        throw 'Không tìm thấy ngân sách';
      }
    } catch (e) {
      throw 'Không thể thêm thu nhập bổ sung: $e';
    }
  }

  Future<void> removeAdditionalIncome(
    String budgetId,
    String additionalIncomeId,
  ) async {
    try {
      final budgetDoc = await _firestore
          .collection(AppConstants.budgetsCollection)
          .doc(budgetId)
          .get();

      if (budgetDoc.exists) {
        final budget = BudgetModel.fromFirestore(budgetDoc);
        final updatedAdditionalIncomes = (budget.additionalIncomes ?? [])
            .where((ai) => ai.id != additionalIncomeId)
            .toList();

        await _firestore
            .collection(AppConstants.budgetsCollection)
            .doc(budgetId)
            .update({
              'additionalIncomes': updatedAdditionalIncomes
                  .map((ai) => ai.toMap())
                  .toList(),
              'updatedAt': Timestamp.fromDate(DateTime.now()),
            });
      } else {
        throw 'Không tìm thấy ngân sách';
      }
    } catch (e) {
      throw 'Không thể xóa thu nhập bổ sung: $e';
    }
  }

  Future<Map<String, dynamic>> getBudgetStatistics(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(AppConstants.budgetsCollection)
          .where('userId', isEqualTo: userId)
          .where('isActive', isEqualTo: true)
          .get();

      double totalBudget = 0;
      double totalSpent = 0;
      int overBudgetCount = 0;
      int nearBudgetCount = 0;

      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        double amount = (data['amount'] ?? 0).toDouble();
        double spentAmount = (data['spentAmount'] ?? 0).toDouble();

        totalBudget += amount;
        totalSpent += spentAmount;

        if (spentAmount > amount) {
          overBudgetCount++;
        } else if (spentAmount >= amount * 0.8) {
          nearBudgetCount++;
        }
      }

      return {
        'totalBudget': totalBudget,
        'totalSpent': totalSpent,
        'remainingBudget': totalBudget - totalSpent,
        'overBudgetCount': overBudgetCount,
        'nearBudgetCount': nearBudgetCount,
        'totalBudgets': snapshot.docs.length,
      };
    } catch (e) {
      throw 'Không thể lấy thống kê ngân sách: $e';
    }
  }

  Future<double> getPreviousMonthRemainingAmount(
    String userId,
    DateTime currentMonth,
  ) async {
    try {
      DateTime previousMonth;
      if (currentMonth.month == 1) {
        previousMonth = DateTime(currentMonth.year - 1, 12, 1);
      } else {
        previousMonth = DateTime(currentMonth.year, currentMonth.month - 1, 1);
      }

      final previousBudget = await getMonthlyBudget(userId, previousMonth);

      if (previousBudget != null) {
        final remainingAmount = previousBudget.remainingAmount;

        return remainingAmount > 0 ? remainingAmount : 0.0;
      }

      return 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  Future<void> createMonthlyBudgetWithRollover(
    String userId,
    DateTime month,
    double baseAmount,
    List<CategoryBudget> categoryBudgets,
  ) async {
    try {
      final rolloverAmount = await getPreviousMonthRemainingAmount(
        userId,
        month,
      );

      final totalAmount = baseAmount + rolloverAmount;

      final budget = BudgetModel(
        id: '',
        userId: userId,
        month: month,
        totalAmount: totalAmount,
        spentAmount: 0.0,
        savedAmount: 0.0,
        categoryBudgets: categoryBudgets,
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await addMonthlyBudget(budget);
    } catch (e) {
      throw 'Không thể tạo ngân sách với chuyển số dư: $e';
    }
  }
}
