import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryBudget {
  final String? categoryId;
  final String? categoryName;
  final double? allocatedAmount;
  final double? spentAmount;
  final double? percentage;

  CategoryBudget({
    this.categoryId,
    this.categoryName,
    this.allocatedAmount,
    this.spentAmount,
    this.percentage,
  });

  Map<String, dynamic> toMap() {
    return {
      'categoryId': categoryId,
      'categoryName': categoryName,
      'allocatedAmount': allocatedAmount,
      'spentAmount': spentAmount,
      'percentage': percentage,
    };
  }

  factory CategoryBudget.fromMap(Map<String, dynamic> map) {
    return CategoryBudget(
      categoryId: map['categoryId'],
      categoryName: map['categoryName'],
      allocatedAmount: map['allocatedAmount']?.toDouble(),
      spentAmount: map['spentAmount']?.toDouble(),
      percentage: map['percentage']?.toDouble(),
    );
  }

  CategoryBudget copyWith({
    String? categoryId,
    String? categoryName,
    double? allocatedAmount,
    double? spentAmount,
    double? percentage,
  }) {
    return CategoryBudget(
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      allocatedAmount: allocatedAmount ?? this.allocatedAmount,
      spentAmount: spentAmount ?? this.spentAmount,
      percentage: percentage ?? this.percentage,
    );
  }

  double get remainingAmount => (allocatedAmount ?? 0) - (spentAmount ?? 0);
  double get spendingPercentage => (allocatedAmount ?? 0) > 0
      ? ((spentAmount ?? 0) / (allocatedAmount ?? 0)) * 100
      : 0;
  bool get isOverBudget => (spentAmount ?? 0) > (allocatedAmount ?? 0);
  bool get isNearBudgetLimit => spendingPercentage >= 80;
}

class AdditionalIncome {
  final String id;
  final String?
  description;
  final double? amount;
  final DateTime? date;
  final String? source;

  AdditionalIncome({
    required this.id,
    this.description,
    this.amount,
    this.date,
    this.source,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'description': description,
      'amount': amount,
      'date': date != null ? Timestamp.fromDate(date!) : null,
      'source': source,
    };
  }

  factory AdditionalIncome.fromMap(Map<String, dynamic> map) {
    return AdditionalIncome(
      id: map['id'] ?? '',
      description: map['description'],
      amount: map['amount']?.toDouble(),
      date: map['date'] != null ? (map['date'] as Timestamp).toDate() : null,
      source: map['source'],
    );
  }

  AdditionalIncome copyWith({
    String? id,
    String? description,
    double? amount,
    DateTime? date,
    String? source,
  }) {
    return AdditionalIncome(
      id: id ?? this.id,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      source: source ?? this.source,
    );
  }
}

class BudgetModel {
  final String id;
  final String? userId;
  final double? totalAmount;
  final double? spentAmount;
  final double? savedAmount;
  final DateTime? month;
  final List<CategoryBudget>? categoryBudgets;
  final List<AdditionalIncome>? additionalIncomes;
  final bool? isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  BudgetModel({
    required this.id,
    this.userId,
    this.totalAmount,
    this.spentAmount,
    this.savedAmount,
    this.month,
    this.categoryBudgets,
    this.additionalIncomes,
    this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory BudgetModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    List<CategoryBudget> categoryBudgets = [];
    if (data['categoryBudgets'] != null) {
      categoryBudgets = (data['categoryBudgets'] as List)
          .map((item) => CategoryBudget.fromMap(item as Map<String, dynamic>))
          .toList();
    }

    List<AdditionalIncome> additionalIncomes = [];
    if (data['additionalIncomes'] != null) {
      try {
        additionalIncomes = (data['additionalIncomes'] as List)
            .map(
              (item) => AdditionalIncome.fromMap(item as Map<String, dynamic>),
            )
            .toList();
      } catch (e) {
        additionalIncomes = [];
      }
    }

    return BudgetModel(
      id: doc.id,
      userId: data['userId'],
      totalAmount: data['totalAmount']?.toDouble(),
      spentAmount: data['spentAmount']?.toDouble(),
      savedAmount: data['savedAmount']?.toDouble(),
      month: data['month'] != null
          ? (data['month'] as Timestamp).toDate()
          : null,
      categoryBudgets: categoryBudgets,
      additionalIncomes: additionalIncomes,
      isActive: data['isActive'],
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'totalAmount': totalAmount,
      'spentAmount': spentAmount,
      'savedAmount': savedAmount,
      'month': month != null ? Timestamp.fromDate(month!) : null,
      'categoryBudgets': categoryBudgets?.map((cb) => cb.toMap()).toList(),
      'additionalIncomes': additionalIncomes?.map((ai) => ai.toMap()).toList(),
      'isActive': isActive,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  BudgetModel copyWith({
    String? id,
    String? userId,
    double? totalAmount,
    double? spentAmount,
    double? savedAmount,
    DateTime? month,
    List<CategoryBudget>? categoryBudgets,
    List<AdditionalIncome>? additionalIncomes,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      totalAmount: totalAmount ?? this.totalAmount,
      spentAmount: spentAmount ?? this.spentAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      month: month ?? this.month,
      categoryBudgets: categoryBudgets ?? this.categoryBudgets,
      additionalIncomes: additionalIncomes ?? this.additionalIncomes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  double get totalAdditionalIncome {
    final result =
        additionalIncomes?.fold(
          0.0,
          (total, income) => total + (income.amount ?? 0),
        ) ??
        0.0;
    return result;
  }

  double get totalAvailableAmount => (totalAmount ?? 0) + totalAdditionalIncome;

  double get remainingAmount => totalAvailableAmount - (spentAmount ?? 0);

  double get spendingPercentage => totalAvailableAmount > 0
      ? ((spentAmount ?? 0) / totalAvailableAmount) * 100
      : 0;

  bool get isOverBudget => (spentAmount ?? 0) > totalAvailableAmount;
  bool get isNearBudgetLimit => spendingPercentage >= 80;
  bool get hasNegativeReserve =>
      ((savedAmount ?? 0) + totalAdditionalIncome) < 0;

  CategoryBudget? getCategoryBudget(String categoryId) {
    try {
      return categoryBudgets?.firstWhere((cb) => cb.categoryId == categoryId);
    } catch (e) {
      return null;
    }
  }

  double get totalAllocatedAmount =>
      categoryBudgets?.fold(
        0.0,
        (total, cb) => total ?? 0 + (cb.allocatedAmount ?? 0),
      ) ??
      0.0;

  double get totalSpentByCategory =>
      categoryBudgets?.fold(
        0.0,
        (total, cb) => total ?? 0 + (cb.spentAmount ?? 0),
      ) ??
      0.0;

  bool get isMonthlyBudget => (categoryBudgets?.isNotEmpty ?? false);
}
