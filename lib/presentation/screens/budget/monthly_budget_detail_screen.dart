import '../../../core/utils/snack_bar_helper.dart';

import 'edit_monthly_budget_screen.dart';
import 'add_additional_income_screen.dart';
import '../expense/add_expense_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/expense_provider.dart';
import '../../../data/models/budget_model.dart';
import '../../../core/utils/navigation_helper.dart';
import '../../../core/utils/number_formatter.dart';

class MonthlyBudgetDetailScreen extends StatefulWidget {
  final BudgetModel budget;

  const MonthlyBudgetDetailScreen({super.key, required this.budget});

  @override
  State<MonthlyBudgetDetailScreen> createState() =>
      _MonthlyBudgetDetailScreenState();
}

class _MonthlyBudgetDetailScreenState extends State<MonthlyBudgetDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<BudgetModel>>(
      stream: Provider.of<ExpenseProvider>(
        context,
        listen: false,
      ).getActiveBudgetsStream(widget.budget.userId!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final budgets = snapshot.data ?? [];
        final budget = budgets.firstWhere(
          (b) => b.id == widget.budget.id,
          orElse: () => widget.budget,
        );
        final spendingPercentage = budget.spendingPercentage;
        final remainingAmount = budget.remainingAmount;
        final isOverBudget =
            (budget.spentAmount ?? 0) > (budget.totalAmount ?? 0);
        final isNearLimit = spendingPercentage >= 80 && !isOverBudget;

        Color progressColor;
        if (isOverBudget) {
          progressColor = Colors.red;
        } else if (isNearLimit) {
          progressColor = Colors.orange;
        } else {
          progressColor = Colors.green;
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'Ngân sách ${budget.month?.month}/${budget.month?.year}',
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {

                    NavigationHelper.navigate(
                      context,
                      EditMonthlyBudgetScreen(budget: budget),
                    );
                  } else if (value == 'delete') {
                    _showDeleteDialog();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 20),
                        SizedBox(width: 8),
                        Text('Chỉnh sửa'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, size: 20, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Xóa', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Row(
                          children: [
                            Container(
                              width: 48.w,
                              height: 48.w,
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).primaryColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.account_balance_wallet,
                                color: Theme.of(context).primaryColor,
                                size: 24.sp,
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Ngân sách tháng ${budget.month?.month ?? 0}/${budget.month?.year ?? 0}',
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Tổng: ${NumberFormatter.formatCurrency(budget.totalAvailableAmount)}',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                color: progressColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: Text(
                                spendingPercentage == 0
                                    ? 'Chưa chi'
                                    : '${spendingPercentage.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                  color: progressColor,
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 20.h),

                        Container(
                          height: 8.h,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: (spendingPercentage / 100).clamp(
                              0.0,
                              1.0,
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                color: progressColor,
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: 16.h),

                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Đã chi',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    NumberFormatter.formatCurrency(
                                      budget.spentAmount ?? 0,
                                    ),
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red[600],
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Còn lại',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    NumberFormatter.formatCurrency(
                                      remainingAmount,
                                    ),
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                      color: remainingAmount >= 0
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.end,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        if ((budget.additionalIncomes?.isNotEmpty ??
                            false)) ...[
                          SizedBox(height: 12.h),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8.r),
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
                                      Icons.trending_up,
                                      color: Colors.green,
                                      size: 20.sp,
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      'Thu nhập bổ sung',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.green,
                                      ),
                                    ),
                                    Spacer(),
                                    Text(
                                      NumberFormatter.formatCurrency(
                                        budget.totalAdditionalIncome,
                                      ),
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green[800],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8.h),
                                ...budget.additionalIncomes!.map((income) {
                                  return Padding(
                                    padding: EdgeInsets.only(bottom: 4.h),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            income.description ?? 'Thu nhập',
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: Colors.green[700],
                                            ),
                                          ),
                                        ),
                                        Text(
                                          NumberFormatter.formatCurrency(
                                            income.amount ?? 0,
                                          ),
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.green[800],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ],

                        if ((budget.savedAmount ?? 0) > 0 ||
                            (budget.totalAdditionalIncome > 0)) ...[
                          SizedBox(height: 12.h),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: Colors.blue.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.savings,
                                      color: Colors.blue,
                                      size: 20.sp,
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      'Số dư dự phòng',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.blue,
                                      ),
                                    ),
                                    Spacer(),
                                    Text(
                                      NumberFormatter.formatCurrency(
                                        (budget.savedAmount ?? 0) +
                                            budget.totalAdditionalIncome,
                                      ),
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue[800],
                                      ),
                                    ),
                                  ],
                                ),
                                if ((budget.savedAmount ?? 0) > 0 &&
                                    budget.totalAdditionalIncome > 0) ...[
                                  SizedBox(height: 8.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Từ ngân sách: ${NumberFormatter.formatCurrency(budget.savedAmount ?? 0)}',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: Colors.blue[700],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 2.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Từ thu nhập bổ sung: ${NumberFormatter.formatCurrency(budget.totalAdditionalIncome)}',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: Colors.green[700],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ] else if ((budget.savedAmount ?? 0) > 0) ...[
                                  SizedBox(height: 8.h),
                                  Text(
                                    'Từ ngân sách ban đầu',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: Colors.blue[700],
                                    ),
                                  ),
                                ] else if (budget.totalAdditionalIncome >
                                    0) ...[
                                  SizedBox(height: 8.h),
                                  Text(
                                    'Từ thu nhập bổ sung',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: Colors.green[700],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 24.h),

                Text(
                  'Chi tiết theo danh mục',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 12.h),

                ...(budget.categoryBudgets ?? []).map((categoryBudget) {
                  final categoryPercentage =
                      (categoryBudget.spentAmount ?? 0) /
                      (categoryBudget.allocatedAmount ?? 1) *
                      100;
                  final categoryColor = categoryBudget.isOverBudget
                      ? Colors.red
                      : categoryPercentage >= 80
                      ? Colors.orange
                      : Colors.green;

                  return Card(
                    margin: EdgeInsets.only(bottom: 8.h),
                    child: Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                categoryBudget.categoryName ?? 'Không có tên',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: categoryColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Text(
                                  categoryPercentage == 0
                                      ? 'Chưa chi'
                                      : '${categoryPercentage.toStringAsFixed(1)}%',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w600,
                                    color: categoryColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          Container(
                            height: 6.h,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(3.r),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: (categoryPercentage / 100).clamp(
                                0.0,
                                1.0,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: categoryColor,
                                  borderRadius: BorderRadius.circular(3.r),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      (categoryBudget.spentAmount ?? 0) == 0
                                          ? 'Đã chi: Chưa chi'
                                          : 'Đã chi: ${NumberFormatter.formatCurrency(categoryBudget.spentAmount ?? 0)}',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: Colors.grey[600],
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 4.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Ngân sách: ${NumberFormatter.formatCurrency(categoryBudget.allocatedAmount ?? 0)}',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[700],
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                SizedBox(height: 24.h),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          NavigationHelper.navigate(
                            context,
                            EditMonthlyBudgetScreen(budget: budget),
                          );
                        },
                        icon: const Icon(Icons.edit),
                        label: const Text('Chỉnh sửa'),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _showDeleteDialog();
                        },
                        icon: const Icon(Icons.delete),
                        label: const Text('Xóa ngân sách'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 12.h),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      NavigationHelper.navigate(
                        context,
                        AddAdditionalIncomeScreen(budget: budget),
                      );
                    },
                    icon: const Icon(Icons.trending_up),
                    label: const Text('Thêm thu nhập bổ sung'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                    ),
                  ),
                ),

                SizedBox(height: 12.h),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      NavigationHelper.navigate(
                        context,
                        AddExpenseScreen(budgetContext: budget),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Thêm chi tiêu từ ngân sách'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa ngân sách'),
        content: Text(
          'Bạn có chắc chắn muốn xóa ngân sách tháng ${widget.budget.month?.month}/${widget.budget.month?.year}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteBudget();
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteBudget() async {
    try {
      final expenseProvider = Provider.of<ExpenseProvider>(
        context,
        listen: false,
      );
      await expenseProvider.deleteBudget(widget.budget.id);

      if (mounted) {
        SnackBarHelper.showMessage('Xóa ngân sách thành công!');
        NavigationHelper.pop(context);
      }
    } catch (e) {
      if (mounted) {
        SnackBarHelper.showError('Lỗi xóa ngân sách: $e');
      }
    }
  }
}
