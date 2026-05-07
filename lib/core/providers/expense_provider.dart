import 'package:flutter/material.dart';
import '../../data/models/expense_model.dart';
import '../../data/models/budget_model.dart';
import '../../core/services/expense_service.dart';
import '../../core/services/budget_service.dart';
import '../../core/services/smart_notification_service.dart';

class ExpenseProvider with ChangeNotifier {
  final ExpenseService _expenseService = ExpenseService();
  final BudgetService _budgetService = BudgetService();

  List<ExpenseModel> _expenses = [];
  List<BudgetModel> _budgets = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ExpenseModel> get expenses => _expenses;
  List<BudgetModel> get budgets => _budgets;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<ExpenseModel> get recentExpenses => _expenses.take(10).toList();

  double get todayExpenses {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);

    return _expenses
        .where(
          (expense) =>
              expense.date?.isAfter(startOfDay) == true &&
              expense.date?.isBefore(endOfDay) == true,
        )
        .fold(0.0, (sum, expense) => sum + (expense.amount ?? 0));
  }

  double get monthExpenses {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    return _expenses
        .where(
          (expense) =>
              expense.date?.isAfter(startOfMonth) == true &&
              expense.date?.isBefore(endOfMonth) == true,
        )
        .fold(0.0, (sum, expense) => sum + (expense.amount ?? 0));
  }

  double get yearExpenses {
    final now = DateTime.now();
    final startOfYear = DateTime(now.year, 1, 1);
    final endOfYear = DateTime(now.year, 12, 31, 23, 59, 59);

    return _expenses
        .where(
          (expense) =>
              expense.date?.isAfter(startOfYear) == true &&
              expense.date?.isBefore(endOfYear) == true,
        )
        .fold(0.0, (sum, expense) => sum + (expense.amount ?? 0));
  }

  Future<void> loadExpenses(String userId) async {
    _setLoading(true);
    try {
      _expenseService.getExpenses(userId).listen((expenses) {
        _expenses = expenses;
        notifyListeners();
      });
      _clearError();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadBudgets(String userId) async {
    _setLoading(true);
    try {
      _budgetService.getActiveBudgets(userId).listen((budgets) {
        _budgets = budgets;
        notifyListeners();
      });
      _clearError();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<BudgetModel?> getCurrentMonthBudget(String userId) async {
    try {
      return await _budgetService.getCurrentMonthBudget(userId);
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  Stream<List<BudgetModel>> getActiveBudgetsStream(String userId) {
    return _budgetService.getActiveBudgets(userId);
  }

  Future<bool> addExpense(ExpenseModel expense) async {
    _setLoading(true);
    try {
      await _expenseService.addExpense(expense);

      await _budgetService.updateBudgetSpentAmount(
        expense.userId ?? '',
        expense.categoryId ?? '',
        expense.amount ?? 0,
      );

      if (expense.userId != null) {
        await SmartNotificationService.onExpenseAdded(expense.userId!, expense);
      }

      _clearError();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addBudget(BudgetModel budget) async {
    _setLoading(true);
    try {
      await _budgetService.addBudget(budget);

      _clearError();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addMonthlyBudget(BudgetModel budget) async {
    _setLoading(true);
    try {
      await _budgetService.addMonthlyBudget(budget);

      _clearError();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateBudget(BudgetModel budget) async {
    _setLoading(true);
    try {
      await _budgetService.updateBudget(budget);

      _clearError();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteBudget(String budgetId) async {
    _setLoading(true);
    try {
      await _budgetService.deleteBudget(budgetId);

      _clearError();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateExpense(ExpenseModel expense) async {
    _setLoading(true);
    try {
      final oldExpense = _expenses.firstWhere((e) => e.id == expense.id);

      await _expenseService.updateExpense(expense);

      final oldAmount = oldExpense.amount ?? 0;
      final newAmount = expense.amount ?? 0;
      final oldCategoryId = oldExpense.categoryId ?? '';
      final newCategoryId = expense.categoryId ?? '';

      if (oldAmount != newAmount || oldCategoryId != newCategoryId) {
        await _budgetService.reduceBudgetSpentAmount(
          oldExpense.userId ?? '',
          oldCategoryId,
          oldAmount,
        );

        await _budgetService.updateBudgetSpentAmount(
          expense.userId ?? '',
          newCategoryId,
          newAmount,
        );
      }

      _clearError();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteExpense(String expenseId) async {
    _setLoading(true);
    try {
      final expense = _expenses.firstWhere((e) => e.id == expenseId);

      await _expenseService.deleteExpense(expenseId);

      await _budgetService.reduceBudgetSpentAmount(
        expense.userId ?? '',
        expense.categoryId ?? '',
        expense.amount ?? 0,
      );

      _clearError();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  List<ExpenseModel> getExpensesByDateRange(DateTime start, DateTime end) {
    return _expenses
        .where(
          (expense) =>
              expense.date?.isAfter(start) == true &&
              expense.date?.isBefore(end) == true,
        )
        .toList();
  }

  List<ExpenseModel> getExpensesByCategory(String categoryId) {
    return _expenses
        .where((expense) => expense.categoryId == categoryId)
        .toList();
  }

  double getTotalByCategory(String categoryId) {
    return _expenses
        .where((expense) => expense.categoryId == categoryId)
        .fold(0.0, (sum, expense) => sum + (expense.amount ?? 0));
  }

  Map<String, double> getCategoryStatistics() {
    Map<String, double> stats = {};
    for (var expense in _expenses) {
      stats[expense.categoryName ?? 'Unknown'] =
          (stats[expense.categoryName ?? 'Unknown'] ?? 0) +
          (expense.amount ?? 0);
    }
    return stats;
  }

  Map<String, double> getMonthlyStatistics() {
    Map<String, double> stats = {};
    for (var expense in _expenses) {
      if (expense.date != null) {
        String monthKey =
            '${expense.date!.year}-${expense.date!.month.toString().padLeft(2, '0')}';
        stats[monthKey] = (stats[monthKey] ?? 0) + (expense.amount ?? 0);
      }
    }
    return stats;
  }

  List<ExpenseModel> searchExpenses(String query) {
    if (query.isEmpty) return _expenses;

    return _expenses
        .where(
          (expense) =>
              (expense.title?.toLowerCase().contains(query.toLowerCase()) ??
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
  }

  List<ExpenseModel> getExpensesForMonth(DateTime date) {
    final startOfMonth = DateTime(date.year, date.month, 1);
    final endOfMonth = DateTime(date.year, date.month + 1, 0, 23, 59, 59);

    return _expenses
        .where(
          (expense) =>
              expense.date?.isAfter(startOfMonth) == true &&
              expense.date?.isBefore(endOfMonth) == true,
        )
        .toList();
  }

  List<ExpenseModel> getExpensesForYear(DateTime date) {
    final startOfYear = DateTime(date.year, 1, 1);
    final endOfYear = DateTime(date.year, 12, 31, 23, 59, 59);

    return _expenses
        .where(
          (expense) =>
              expense.date?.isAfter(startOfYear) == true &&
              expense.date?.isBefore(endOfYear) == true,
        )
        .toList();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }

  Future<double> getPreviousMonthRemainingAmount(
    String userId,
    DateTime currentMonth,
  ) async {
    try {
      return await _budgetService.getPreviousMonthRemainingAmount(
        userId,
        currentMonth,
      );
    } catch (e) {
      _setError(e.toString());
      return 0.0;
    }
  }

  Future<bool> createMonthlyBudgetWithRollover(
    String userId,
    DateTime month,
    double baseAmount,
    List<CategoryBudget> categoryBudgets,
  ) async {
    _setLoading(true);
    try {
      await _budgetService.createMonthlyBudgetWithRollover(
        userId,
        month,
        baseAmount,
        categoryBudgets,
      );
      _clearError();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }
}
