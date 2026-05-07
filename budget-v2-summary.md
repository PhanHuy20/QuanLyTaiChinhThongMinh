# Budget System V2 - Ngân sách tổng thể + Phân bổ theo mục

## 🎯 **Tổng quan hệ thống mới:**

### **Cách tiếp cận:**
- ✅ **Ngân sách tổng thể** cho tháng
- ✅ **Phân bổ theo danh mục** với tỷ lệ phần trăm
- ✅ **Tự động cập nhật** khi thêm chi tiêu
- ✅ **Cảnh báo thông minh** khi gần hết/vượt ngân sách

## 🏗️ **Kiến trúc mới:**

### **1. CategoryBudget Model:**
```dart
class CategoryBudget {
  String categoryId;
  String categoryName;
  double allocatedAmount;    // Số tiền phân bổ
  double spentAmount;        // Số tiền đã chi
  double percentage;         // Phần trăm phân bổ
}
```

### **2. BudgetModel mới:**
```dart
class BudgetModel {
  String id;
  String userId;
  double totalAmount;        // Tổng ngân sách tháng
  double spentAmount;        // Tổng đã chi
  double savedAmount;        // Số tiền tiết kiệm
  DateTime month;            // Tháng/năm
  List<CategoryBudget> categoryBudgets; // Ngân sách từng mục
  
  // Legacy fields for backward compatibility
  String? categoryId;
  String? categoryName;
  double? amount;
  DateTime? startDate;
  DateTime? endDate;
}
```

## 📱 **UI/UX mới:**

### **1. CreateMonthlyBudgetScreen:**
- **Chọn tháng/năm**
- **Nhập tổng ngân sách**
- **Phân bổ theo danh mục** với slider/input
- **Nút "Phân bổ đều"** tự động chia đều
- **Tóm tắt real-time** tổng phân bổ vs tổng ngân sách
- **Validation** đảm bảo tổng phân bổ = tổng ngân sách

### **2. MonthlyBudgetCard:**
- **Header** với tháng/năm và tổng ngân sách
- **Progress bar** hiển thị % đã chi
- **Chi tiết theo mục** (top 3)
- **Cảnh báo màu sắc:**
  - 🟢 Xanh: < 80% ngân sách
  - 🟠 Cam: 80-100% ngân sách
  - 🔴 Đỏ: > 100% ngân sách

### **3. HomeScreen cập nhật:**
- **Hiển thị ngân sách tháng hiện tại**
- **Empty state** khi chưa có ngân sách
- **Navigation** đến tạo ngân sách tháng

## 🔄 **Luồng hoạt động:**

### **1. Tạo ngân sách tháng:**
```
User → CreateMonthlyBudgetScreen
├── Chọn tháng: 12/2024
├── Nhập tổng: 5,000,000₫
├── Phân bổ:
│   ├── 🍕 Ăn uống: 2,000,000₫ (40%)
│   ├── 👕 Mua sắm: 1,000,000₫ (20%)
│   ├── 🎬 Giải trí: 500,000₫ (10%)
│   ├── ⛽ Xăng xe: 800,000₫ (16%)
│   └── 💰 Tiết kiệm: 700,000₫ (14%)
└── Lưu → Firestore
```

### **2. Thêm chi tiêu:**
```
User → AddExpenseScreen
├── Chọn danh mục: "Ăn uống"
├── Nhập số tiền: 50,000₫
└── Lưu → Tự động cập nhật ngân sách:
    ├── Total spent: +50,000₫
    ├── Category spent: +50,000₫
    └── UI real-time update
```

### **3. Hiển thị ngân sách:**
```
HomeScreen → MonthlyBudgetCard
├── 📊 Tổng: 5,000,000₫
├── 💸 Đã chi: 3,200,000₫ (64%)
├── 💰 Còn lại: 1,800,000₫ (36%)
├── 📋 Chi tiết:
│   ├── 🍕 Ăn uống: 1,500,000₫/2,000,000₫ (75%) ⚠️
│   ├── 👕 Mua sắm: 800,000₫/1,000,000₫ (80%) ⚠️
│   └── 🎬 Giải trí: 200,000₫/500,000₫ (40%) ✅
└── Cảnh báo: "Bạn đã chi 64% ngân sách tháng"
```

## 🛠️ **Services cập nhật:**

### **BudgetService mới:**
```dart
// Get monthly budget
Future<BudgetModel?> getMonthlyBudget(String userId, DateTime month)

// Get current month budget
Future<BudgetModel?> getCurrentMonthBudget(String userId)

// Update budget when expense added
Future<void> updateBudgetSpentAmount(String userId, String categoryId, double amount)

// Add monthly budget
Future<void> addMonthlyBudget(BudgetModel budget)
```

### **ExpenseProvider cập nhật:**
```dart
// Add expense with budget update
Future<bool> addExpense(ExpenseModel expense) {
  // Add expense to Firestore
  await _expenseService.addExpense(expense);
  
  // Update budget automatically
  await _budgetService.updateBudgetSpentAmount(
    expense.userId, 
    expense.categoryId, 
    expense.amount,
  );
}

// Add monthly budget
Future<bool> addMonthlyBudget(BudgetModel budget)

// Get current month budget
Future<BudgetModel?> getCurrentMonthBudget(String userId)
```

## 🎨 **UI Components mới:**

### **1. CreateMonthlyBudgetScreen:**
- Form validation
- Real-time calculation
- Auto-distribute feature
- Summary card
- Loading states

### **2. MonthlyBudgetCard:**
- Progress indicators
- Color-coded warnings
- Category breakdown
- Responsive design

### **3. Navigation updates:**
- HomeScreen → CreateMonthlyBudgetScreen
- Budget management integration
- Seamless user flow

## 🔧 **Backward Compatibility:**

### **Legacy Support:**
- ✅ Giữ nguyên BudgetModel cũ
- ✅ Legacy fields trong model mới
- ✅ Có thể migrate dần dần
- ✅ Không break existing data

### **Migration Path:**
```
Legacy Budget (single category) → Monthly Budget (multi-category)
├── Keep existing data
├── Add new fields
├── Gradual migration
└── Full feature parity
```

## 🚀 **Lợi ích:**

### **1. Quản lý tài chính tốt hơn:**
- ✅ **Tổng quan** tài chính rõ ràng
- ✅ **Phân bổ hợp lý** theo nhu cầu
- ✅ **Kiểm soát** chi tiêu hiệu quả
- ✅ **Tiết kiệm** có kế hoạch

### **2. UX/UI cải thiện:**
- ✅ **Trực quan** với progress bars
- ✅ **Cảnh báo thông minh** với màu sắc
- ✅ **Thông tin chi tiết** theo mục
- ✅ **Navigation** mượt mà

### **3. Tính năng nâng cao:**
- ✅ **Tự động cập nhật** ngân sách
- ✅ **Real-time** synchronization
- ✅ **Flexible** phân bổ
- ✅ **Scalable** architecture

## 📱 **Test scenarios:**

### **1. Tạo ngân sách tháng:**
- ✅ Chọn tháng/năm
- ✅ Nhập tổng ngân sách
- ✅ Phân bổ theo danh mục
- ✅ Validation form
- ✅ Lưu thành công

### **2. Thêm chi tiêu:**
- ✅ Chọn danh mục có ngân sách
- ✅ Nhập số tiền
- ✅ Tự động cập nhật ngân sách
- ✅ UI real-time update

### **3. Hiển thị ngân sách:**
- ✅ Progress bar chính xác
- ✅ Cảnh báo màu sắc đúng
- ✅ Chi tiết theo mục
- ✅ Navigation hoạt động

## 🎯 **Kết luận:**

**Budget System V2 đã hoàn thành với:**
- ✅ **Ngân sách tổng thể** + phân bổ theo mục
- ✅ **UI/UX hiện đại** và trực quan
- ✅ **Tự động cập nhật** khi chi tiêu
- ✅ **Cảnh báo thông minh** với màu sắc
- ✅ **Backward compatibility** đầy đủ
- ✅ **Scalable architecture** cho tương lai

**Hệ thống quản lý tài chính cá nhân đã được nâng cấp lên tầm cao mới!** 🚀
