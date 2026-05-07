# Budget Feature - Tạo ngân sách

## 🎯 **Tính năng đã thêm:**

### **1. Màn hình tạo ngân sách (`AddBudgetScreen`)**
- **Đường dẫn**: `lib/screens/budget/add_budget_screen.dart`
- **Chức năng**:
  - Chọn danh mục chi tiêu
  - Nhập số tiền ngân sách
  - Chọn ngày bắt đầu và kết thúc
  - Validation form
  - Lưu ngân sách vào Firestore

### **2. Màn hình quản lý ngân sách (`BudgetListScreen`)**
- **Đường dẫn**: `lib/screens/budget/budget_list_screen.dart`
- **Chức năng**:
  - Hiển thị danh sách tất cả ngân sách
  - Xóa ngân sách (swipe to delete)
  - Refresh danh sách
  - Navigation đến tạo ngân sách mới

### **3. Cập nhật HomeScreen**
- **Thêm action cho nút "Tạo ngân sách"**
- **Thêm nút "Xem tất cả" ngân sách**
- **Load budgets khi khởi tạo**

### **4. Cập nhật ExpenseProvider**
- **Thêm method `addBudget()`**
- **Thêm method `deleteBudget()`**
- **Tích hợp với BudgetService**

## 🔧 **Các thay đổi code:**

### **AddBudgetScreen Features:**
```dart
// Form validation
if (!_formKey.currentState!.validate()) return;
if (_selectedCategory == null) {
  // Show error message
}

// Save budget
final budget = BudgetModel(
  id: '',
  userId: authProvider.user!.id,
  categoryId: _selectedCategory!.id,
  categoryName: _selectedCategory!.name,
  amount: double.parse(_amountController.text),
  spentAmount: 0.0,
  startDate: _startDate,
  endDate: _endDate,
  isActive: true,
  createdAt: DateTime.now(),
  updatedAt: DateTime.now(),
);

await expenseProvider.addBudget(budget);
```

### **HomeScreen Navigation:**
```dart
// Tạo ngân sách mới
void _navigateToAddBudget() {
  NavigationHelper.navigate(context, const AddBudgetScreen());
}

// Xem tất cả ngân sách
TextButton(
  onPressed: () {
    NavigationHelper.navigate(context, const BudgetListScreen());
  },
  child: const Text('Xem tất cả'),
),
```

### **ExpenseProvider Methods:**
```dart
// Add budget
Future<bool> addBudget(BudgetModel budget) async {
  _setLoading(true);
  try {
    await _budgetService.addBudget(budget);
    _budgets.insert(0, budget);
    _clearError();
    notifyListeners();
    return true;
  } catch (e) {
    _setError(e.toString());
    return false;
  } finally {
    _setLoading(false);
  }
}

// Delete budget
Future<bool> deleteBudget(String budgetId) async {
  _setLoading(true);
  try {
    await _budgetService.deleteBudget(budgetId);
    _budgets.removeWhere((budget) => budget.id == budgetId);
    _clearError();
    notifyListeners();
    return true;
  } catch (e) {
    _setError(e.toString());
    return false;
  } finally {
    _setLoading(false);
  }
}
```

## 🚀 **Cách sử dụng:**

### **1. Từ trang chủ:**
- **Nút "Tạo ngân sách"** → Mở màn hình tạo ngân sách
- **Nút "Tạo mới"** → Mở màn hình tạo ngân sách
- **Nút "Xem tất cả"** → Mở màn hình quản lý ngân sách

### **2. Từ màn hình quản lý ngân sách:**
- **FloatingActionButton** → Tạo ngân sách mới
- **Swipe left** → Xóa ngân sách
- **Pull to refresh** → Làm mới danh sách

### **3. Từ màn hình tạo ngân sách:**
- **Chọn danh mục** → Dropdown với tất cả categories
- **Nhập số tiền** → TextField với validation
- **Chọn ngày** → DatePicker cho start/end date
- **Nút "Lưu"** → Lưu ngân sách và quay về

## 📱 **UI/UX Features:**

### **AddBudgetScreen:**
- ✅ Form validation
- ✅ Loading state
- ✅ Error handling
- ✅ Date picker
- ✅ Category dropdown
- ✅ Responsive design

### **BudgetListScreen:**
- ✅ Empty state
- ✅ Pull to refresh
- ✅ Swipe to delete
- ✅ Loading indicator
- ✅ Confirmation dialog

### **HomeScreen Integration:**
- ✅ Action buttons
- ✅ Navigation
- ✅ Auto load budgets

## 🔄 **Data Flow:**

```
HomeScreen → AddBudgetScreen → ExpenseProvider → BudgetService → Firestore
     ↓
BudgetListScreen ← ExpenseProvider ← BudgetService ← Firestore
```

## 🧪 **Test:**

```bash
cd /Users/minhmac/expense_management
flutter run
```

**Test scenarios:**
1. ✅ Tạo ngân sách từ trang chủ
2. ✅ Xem danh sách ngân sách
3. ✅ Xóa ngân sách
4. ✅ Validation form
5. ✅ Error handling

## 📋 **Next Steps (Optional):**

### **Có thể thêm:**
1. **Edit Budget** - Chỉnh sửa ngân sách
2. **Budget Progress** - Thanh tiến độ chi tiêu
3. **Budget Notifications** - Thông báo khi gần hết ngân sách
4. **Budget Reports** - Báo cáo ngân sách
5. **Recurring Budgets** - Ngân sách định kỳ

**Feature tạo ngân sách đã hoàn thành!** 🎉
