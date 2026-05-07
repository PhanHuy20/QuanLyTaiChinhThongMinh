import '../../../core/utils/snack_bar_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/expense_provider.dart';
import '../../../core/services/category_service.dart';
import '../../../data/models/budget_model.dart';
import '../../../data/models/category_model.dart';
import '../../../core/utils/navigation_helper.dart';
import '../../../core/utils/number_formatter.dart';

class CreateMonthlyBudgetScreen extends StatefulWidget {
  const CreateMonthlyBudgetScreen({super.key});

  @override
  State<CreateMonthlyBudgetScreen> createState() =>
      _CreateMonthlyBudgetScreenState();
}

class _CreateMonthlyBudgetScreenState extends State<CreateMonthlyBudgetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _totalAmountController = TextEditingController();
  List<TextEditingController> _categoryControllers = [];

  DateTime _selectedMonth = DateTime.now();
  List<CategoryBudgetInput> _categoryBudgets = [];
  bool _isLoading = false;
  double _rolloverAmount = 0.0;
  bool _hasRollover = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _totalAmountController.dispose();
    for (var controller in _categoryControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadCategories() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user != null) {
      final categoryService = CategoryService();
      try {
        final categories = await categoryService.getCategories(
          authProvider.user!.id,
        );

        final expenseProvider = Provider.of<ExpenseProvider>(
          // ignore: use_build_context_synchronously
          context,
          listen: false,
        );
        final rolloverAmount = await expenseProvider
            .getPreviousMonthRemainingAmount(
              authProvider.user!.id,
              _selectedMonth,
            );

        setState(() {
          _rolloverAmount = rolloverAmount;
          _hasRollover = rolloverAmount > 0;

          _categoryBudgets = categories.map((category) {
            return CategoryBudgetInput(
              category: category,
              allocatedAmount: 0.0,
              percentage: 0.0,
            );
          }).toList();

          _categoryControllers = categories
              .map((_) => TextEditingController())
              .toList();
        });
      } catch (e) {
        if (mounted) {
          SnackBarHelper.showError('Lỗi tải danh mục: $e');
        }
      }
    }
  }

  Future<void> _selectMonth(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        _selectedMonth = picked;
      });
    }
  }

  void _updateCategoryBudget(int index, double amount) {
    setState(() {
      _categoryBudgets[index] = _categoryBudgets[index].copyWith(
        allocatedAmount: amount,
      );
    });
    _updatePercentages();
  }

  void _updatePercentages() {
    final totalAmount = NumberFormatter.parseFormattedString(
      _totalAmountController.text,
    );
    if (totalAmount > 0) {
      setState(() {
        _categoryBudgets = _categoryBudgets.map((cb) {
          final percentage = (cb.allocatedAmount / totalAmount) * 100;
          return cb.copyWith(percentage: percentage);
        }).toList();
      });
    }
  }

  void _autoDistribute() {
    final totalAmount = NumberFormatter.parseFormattedString(
      _totalAmountController.text,
    );

    if (totalAmount > 0 && _categoryBudgets.isNotEmpty) {
      final amountPerCategory = totalAmount / _categoryBudgets.length;

      setState(() {
        _categoryBudgets = _categoryBudgets.map((cb) {
          return cb.copyWith(
            allocatedAmount: amountPerCategory,
            percentage: (amountPerCategory / totalAmount) * 100,
          );
        }).toList();

        for (int i = 0; i < _categoryControllers.length; i++) {
          final formattedAmount = NumberFormatter.formatNumber(
            amountPerCategory,
          );
          _categoryControllers[i].text = formattedAmount;
        }
      });
    }
  }

  Future<void> _saveMonthlyBudget() async {
    if (!_formKey.currentState!.validate()) return;

    final totalAmount = NumberFormatter.parseFormattedString(
      _totalAmountController.text,
    );
    if (totalAmount <= 0) {
      SnackBarHelper.showError('Vui lòng nhập số tiền ngân sách hợp lệ');

      return;
    }

    final totalAllocated = _categoryBudgets.fold(
      0.0,
      (sum, cb) => sum + cb.allocatedAmount,
    );
    if (totalAllocated > totalAmount) {
      SnackBarHelper.showError(
        'Tổng phân bổ không được vượt quá tổng ngân sách',
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final expenseProvider = Provider.of<ExpenseProvider>(
        context,
        listen: false,
      );

      if (authProvider.user != null) {
        final categoryBudgets = _categoryBudgets
            .where((cb) => cb.allocatedAmount > 0)
            .map(
              (cb) => CategoryBudget(
                categoryId: cb.category.id,
                categoryName: cb.category.name,
                allocatedAmount: cb.allocatedAmount,
                spentAmount: 0.0,
                percentage: cb.percentage,
              ),
            )
            .toList();

        final allocatedAmount = categoryBudgets.fold(
          0.0,
          (sum, cb) => sum + (cb.allocatedAmount ?? 0),
        );
        final remainingAmount = totalAmount - allocatedAmount;

        if (_hasRollover) {
          await expenseProvider.createMonthlyBudgetWithRollover(
            authProvider.user!.id,
            DateTime(_selectedMonth.year, _selectedMonth.month, 1),
            totalAmount,
            categoryBudgets,
          );
        } else {
          final budget = BudgetModel(
            id: '',
            userId: authProvider.user!.id,
            totalAmount: totalAmount,
            spentAmount: 0.0,
            savedAmount: remainingAmount,
            month: DateTime(_selectedMonth.year, _selectedMonth.month, 1),
            categoryBudgets: categoryBudgets,
            isActive: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          await expenseProvider.addMonthlyBudget(budget);
        }

        if (mounted) {
          String message = 'Tạo ngân sách tháng thành công!';

          if (_hasRollover) {
            message +=
                '\nĐã chuyển ${NumberFormatter.formatCurrency(_rolloverAmount)} từ tháng trước.';
          }

          final finalRemainingAmount =
              totalAmount + _rolloverAmount - allocatedAmount;
          if (finalRemainingAmount > 0) {
            message +=
                '\nSố dư dự phòng: ${NumberFormatter.formatCurrency(finalRemainingAmount)}';
          }

          SnackBarHelper.showMessage(message);
          NavigationHelper.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        SnackBarHelper.showError('Lỗi tạo ngân sách: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tạo ngân sách tháng'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            TextButton(
              onPressed: _isLoading ? null : _saveMonthlyBudget,
              child: Text(
                'Lưu',
                style: TextStyle(
                  color: _isLoading
                      ? Colors.grey
                      : Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tháng/Năm',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8.h),
                InkWell(
                  onTap: () => _selectMonth(context),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, color: Colors.grey[600]),
                        SizedBox(width: 12.w),
                        Text(
                          '${_selectedMonth.month}/${_selectedMonth.year}',
                          style: TextStyle(fontSize: 16.sp),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                if (_hasRollover) ...[
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: Colors.green.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.account_balance_wallet,
                              color: Colors.green,
                              size: 20.sp,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              'Số dư từ tháng trước',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Bạn có ${NumberFormatter.formatCurrency(_rolloverAmount)} từ tháng trước sẽ được tự động cộng vào ngân sách tháng này.',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.green[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],

                Text(
                  'Tổng ngân sách tháng',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8.h),
                TextFormField(
                  controller: _totalAmountController,
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    final formatted = NumberFormatter.formatInput(value);
                    if (formatted != value) {
                      _totalAmountController.value = TextEditingValue(
                        text: formatted,
                        selection: TextSelection.collapsed(
                          offset: formatted.length,
                        ),
                      );
                    }
                    _updatePercentages();

                    for (var controller in _categoryControllers) {
                      controller.clear();
                    }
                  },
                  decoration: InputDecoration(
                    hintText: 'Nhập tổng ngân sách tháng',
                    prefixText: '₫ ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập tổng ngân sách';
                    }
                    final amount = NumberFormatter.parseFormattedString(value);
                    if (amount <= 0) {
                      return 'Số tiền phải lớn hơn 0';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 16.h),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _autoDistribute,
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Phân bổ đều'),
                  ),
                ),

                SizedBox(height: 20.h),

                Text(
                  'Phân bổ theo danh mục',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 12.h),

                ...List.generate(_categoryBudgets.length, (index) {
                  final categoryBudget = _categoryBudgets[index];
                  return Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: Card(
                      child: Padding(
                        padding: EdgeInsets.all(12.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  categoryBudget.category.icon ?? '',
                                  style: TextStyle(fontSize: 20.sp),
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: Text(
                                    categoryBudget.category.name ?? '',
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${categoryBudget.percentage.toStringAsFixed(1)}%',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            TextFormField(
                              controller: index < _categoryControllers.length
                                  ? _categoryControllers[index]
                                  : null,
                              keyboardType: TextInputType.number,
                              onChanged: (value) {
                                final formatted = NumberFormatter.formatInput(
                                  value,
                                );
                                if (formatted != value &&
                                    index < _categoryControllers.length) {
                                  _categoryControllers[index].value =
                                      TextEditingValue(
                                        text: formatted,
                                        selection: TextSelection.collapsed(
                                          offset: formatted.length,
                                        ),
                                      );
                                }

                                final amount =
                                    NumberFormatter.parseFormattedString(
                                      formatted,
                                    );
                                _updateCategoryBudget(index, amount);
                              },
                              decoration: InputDecoration(
                                hintText: 'Nhập số tiền phân bổ',
                                prefixText: '₫ ',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),

                SizedBox(height: 30.h),

                Card(
                  color: Colors.blue[50],
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tóm tắt',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Tổng ngân sách:'),
                            Text(
                              NumberFormatter.formatCurrency(
                                NumberFormatter.parseFormattedString(
                                  _totalAmountController.text,
                                ),
                              ),
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Đã phân bổ:'),
                            Text(
                              NumberFormatter.formatCurrency(
                                _categoryBudgets.fold(
                                  0.0,
                                  (sum, cb) => sum + cb.allocatedAmount,
                                ),
                              ),
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Số dư dự phòng:'),
                            Text(
                              NumberFormatter.formatCurrency(
                                (NumberFormatter.parseFormattedString(
                                      _totalAmountController.text,
                                    ) -
                                    _categoryBudgets.fold(
                                      0.0,
                                      (sum, cb) => sum + cb.allocatedAmount,
                                    )),
                              ),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveMonthlyBudget,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                    ),
                    child: _isLoading
                        ? SizedBox(
                            height: 20.h,
                            width: 20.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Text(
                            'Tạo ngân sách tháng',
                            style: TextStyle(fontSize: 16.sp),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CategoryBudgetInput {
  final CategoryModel category;
  final double allocatedAmount;
  final double percentage;

  CategoryBudgetInput({
    required this.category,
    required this.allocatedAmount,
    required this.percentage,
  });

  CategoryBudgetInput copyWith({
    CategoryModel? category,
    double? allocatedAmount,
    double? percentage,
  }) {
    return CategoryBudgetInput(
      category: category ?? this.category,
      allocatedAmount: allocatedAmount ?? this.allocatedAmount,
      percentage: percentage ?? this.percentage,
    );
  }
}
