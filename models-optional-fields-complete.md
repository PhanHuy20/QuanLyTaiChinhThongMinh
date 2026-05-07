# Models Updated to Optional Fields

## ✅ **Đã hoàn thành:**

### **1. UserModel (`user_model.dart`):**
```dart
// Before:
final String email;           // required
final String displayName;     // required
final DateTime createdAt;     // required
final DateTime updatedAt;     // required

// After:
final String? email;          // optional
final String? displayName;    // optional
final DateTime? createdAt;    // optional
final DateTime? updatedAt;    // optional
```

**Changes:**
- ✅ Constructor parameters made optional
- ✅ fromFirestore() handles null values
- ✅ toFirestore() handles null timestamps
- ✅ copyWith() unchanged (already handles optional)

### **2. CategoryModel (`category_model.dart`):**
```dart
// Before:
final String name;            // required
final String icon;            // required
final int color;              // required
final bool isDefault;         // required (with default false)

// After:
final String? name;           // optional
final String? icon;           // optional
final int? color;             // optional
final bool? isDefault;        // optional
```

**Changes:**
- ✅ Constructor parameters made optional
- ✅ fromMap() handles null values
- ✅ toMap() unchanged (already handles optional)
- ✅ copyWith() unchanged (already handles optional)

### **3. ExpenseModel (`expense_model.dart`):**
```dart
// Before:
final String userId;          // required
final String title;           // required
final String description;     // required
final double amount;          // required
final String categoryId;      // required
final String categoryName;    // required
final String categoryIcon;    // required
final int categoryColor;      // required
final DateTime date;          // required
final DateTime createdAt;     // required
final DateTime updatedAt;     // required
final String? receiptImageUrl; // already optional

// After:
final String? userId;         // optional
final String? title;          // optional
final String? description;    // optional
final double? amount;         // optional
final String? categoryId;     // optional
final String? categoryName;   // optional
final String? categoryIcon;   // optional
final int? categoryColor;     // optional
final DateTime? date;         // optional
final DateTime? createdAt;    // optional
final DateTime? updatedAt;    // optional
final List<String>? imageUrls; // optional (renamed from receiptImageUrl)
```

**Changes:**
- ✅ Constructor parameters made optional
- ✅ fromFirestore() handles null values
- ✅ toFirestore() handles null timestamps
- ✅ copyWith() updated for imageUrls
- ✅ Field renamed: receiptImageUrl → imageUrls (List<String>)

### **4. CategoryBudget (`budget_model.dart`):**
```dart
// Before:
final String categoryId;      // required
final String categoryName;    // required
final double allocatedAmount; // required
final double spentAmount;     // required
final double percentage;      // required

// After:
final String? categoryId;     // optional
final String? categoryName;   // optional
final double? allocatedAmount; // optional
final double? spentAmount;    // optional
final double? percentage;     // optional
```

**Changes:**
- ✅ Constructor parameters made optional
- ✅ fromMap() handles null values
- ✅ Helper methods updated with null safety:
  - `remainingAmount` → `(allocatedAmount ?? 0) - (spentAmount ?? 0)`
  - `spendingPercentage` → handles null values
  - `isOverBudget` → handles null values
  - `isNearBudgetLimit` → handles null values

### **5. BudgetModel (`budget_model.dart`):**
```dart
// Before:
final String userId;          // required
final double totalAmount;     // required
final double spentAmount;     // required
final double savedAmount;     // required
final DateTime month;         // required
final List<CategoryBudget> categoryBudgets; // required
final bool isActive;          // required
final DateTime createdAt;     // required
final DateTime updatedAt;     // required

// After:
final String? userId;         // optional
final double? totalAmount;    // optional
final double? spentAmount;    // optional
final double? savedAmount;    // optional
final DateTime? month;        // optional
final List<CategoryBudget>? categoryBudgets; // optional
final bool? isActive;         // optional
final DateTime? createdAt;    // optional
final DateTime? updatedAt;    // optional
```

**Changes:**
- ✅ Constructor parameters made optional
- ✅ fromFirestore() handles null values
- ✅ toFirestore() handles null timestamps and lists
- ✅ Helper methods updated with null safety:
  - `remainingAmount` → `(totalAmount ?? 0) - (spentAmount ?? 0)`
  - `spendingPercentage` → handles null values
  - `isOverBudget` → handles null values
  - `isNearBudgetLimit` → handles null values
  - `legacyRemainingAmount` → handles null values
  - `legacySpendingPercentage` → handles null values
  - `getCategoryBudget()` → handles null list
  - `totalAllocatedAmount` → handles null list
  - `totalSpentByCategory` → handles null list
  - `isMonthlyBudget` → handles null list

## 🔧 **Null Safety Updates:**

### **1. Helper Methods:**
```dart
// Before:
double get remainingAmount => totalAmount - spentAmount;

// After:
double get remainingAmount => (totalAmount ?? 0) - (spentAmount ?? 0);
```

### **2. List Operations:**
```dart
// Before:
categoryBudgets.fold(0.0, (sum, cb) => sum + cb.allocatedAmount)

// After:
categoryBudgets?.fold(0.0, (sum, cb) => sum + (cb.allocatedAmount ?? 0)) ?? 0.0
```

### **3. Timestamp Handling:**
```dart
// Before:
'createdAt': Timestamp.fromDate(createdAt),

// After:
'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
```

### **4. Null Checks:**
```dart
// Before:
bool get isMonthlyBudget => categoryBudgets.isNotEmpty;

// After:
bool get isMonthlyBudget => (categoryBudgets?.isNotEmpty ?? false);
```

## 📱 **Impact on Screens:**

### **⚠️ Screens that may need updates:**
1. **AddExpenseScreen** - Handle optional fields in ExpenseModel
2. **EditExpenseScreen** - Handle optional fields in ExpenseModel
3. **ExpenseDetailScreen** - Handle optional fields in ExpenseModel
4. **ExpenseCard** - Handle optional fields in ExpenseModel
5. **CreateMonthlyBudgetScreen** - Handle optional fields in BudgetModel
6. **EditMonthlyBudgetScreen** - Handle optional fields in BudgetModel
7. **MonthlyBudgetDetailScreen** - Handle optional fields in BudgetModel
8. **MonthlyBudgetCard** - Handle optional fields in BudgetModel
9. **BudgetCard** - Handle optional fields in BudgetModel
10. **HomeScreen** - Handle optional fields in BudgetModel

### **🛠️ Common Patterns Needed:**
```dart
// For displaying optional strings:
Text(expense.description ?? 'Không có mô tả')

// For displaying optional numbers:
Text(NumberFormatter.formatCurrency(expense.amount ?? 0))

// For displaying optional dates:
Text(AppDateUtils.formatDate(expense.date ?? DateTime.now()))

// For displaying optional colors:
Color(expense.categoryColor ?? Colors.grey.value)

// For checking optional booleans:
if (budget.isActive ?? false) { ... }

// For handling optional lists:
if ((expense.imageUrls?.isNotEmpty ?? false)) { ... }
```

## ✅ **Benefits:**

1. **Flexibility** - Models can handle partial data
2. **Migration Support** - Easier to handle database migrations
3. **API Compatibility** - Works with APIs that return partial data
4. **Error Resilience** - App won't crash on missing fields
5. **Development Speed** - Easier to create test data

## 🚀 **Next Steps:**

1. **Update Screens** - Add null safety checks to all screens
2. **Test Thoroughly** - Test with null data scenarios
3. **Update Services** - Ensure services handle optional fields
4. **Update Providers** - Ensure providers handle optional fields
5. **Add Validation** - Add validation where required fields are needed

**All models are now optional and null-safe!** 🎉
