import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../data/models/budget_model.dart';
import '../../../core/utils/number_formatter.dart';
import '../../../core/utils/navigation_helper.dart';
import '../../screens/budget/add_additional_income_screen.dart';

class MonthlyBudgetCard extends StatelessWidget {
  final BudgetModel budget;
  final VoidCallback? onTap;
  final double previousMonthBalance;

  const MonthlyBudgetCard({
    super.key,
    required this.budget,
    this.onTap,
    this.previousMonthBalance = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final totalAvailableWithRollover =
        budget.totalAvailableAmount + previousMonthBalance;
    final remainingAmountWithRollover =
        totalAvailableWithRollover - (budget.spentAmount ?? 0);
    final spendingPercentage = totalAvailableWithRollover > 0
        ? ((budget.spentAmount ?? 0) / totalAvailableWithRollover) * 100
        : 0;
    final isOverBudget = (budget.spentAmount ?? 0) > totalAvailableWithRollover;
    final isNearLimit = spendingPercentage >= 80;

    Color progressColor;
    if (isOverBudget) {
      progressColor = Colors.red;
    } else if (isNearLimit) {
      progressColor = Colors.orange;
    } else {
      progressColor = Colors.green;
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      Icons.account_balance_wallet,
                      color: Theme.of(context).primaryColor,
                      size: 24.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ngân sách tháng ${budget.month?.month ?? 0}/${budget.month?.year ?? 0}',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tổng: ${NumberFormatter.formatCurrency(totalAvailableWithRollover)}',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.grey[600],
                              ),
                            ),
                            if (previousMonthBalance > 0) ...[
                              SizedBox(height: 4.h),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.account_balance,
                                    size: 12.sp,
                                    color: Colors.blue[600],
                                  ),
                                  SizedBox(width: 4.w),
                                  Expanded(
                                    child: Text(
                                      'Số dư tháng trước: ${NumberFormatter.formatCurrency(previousMonthBalance)}',
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        color: Colors.blue[600],
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  IconButton(
                    onPressed: () {
                      NavigationHelper.navigate(
                        context,
                        AddAdditionalIncomeScreen(budget: budget),
                      );
                    },
                    icon: Icon(
                      Icons.add_circle_outline,
                      color: Colors.green,
                      size: 24.sp,
                    ),
                    tooltip: 'Thêm thu nhập bổ sung',
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: progressColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      spendingPercentage == 0
                          ? 'Chưa chi'
                          : '${spendingPercentage.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color: progressColor,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16.h),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Đã chi: ${NumberFormatter.formatCurrency(budget.spentAmount ?? 0)}',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: 4.h),
                        child: Text(
                          'Còn lại: ${NumberFormatter.formatCurrency(remainingAmountWithRollover)}',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: remainingAmountWithRollover >= 0
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: 4.h),
                        child: Row(
                          children: [
                            Icon(
                              Icons.savings,
                              size: 16.sp,
                              color:
                                  ((budget.savedAmount ?? 0) +
                                          budget.totalAdditionalIncome) >=
                                      0
                                  ? Colors.blue
                                  : Colors.red,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              'Số dư dự phòng: ${NumberFormatter.formatCurrency((budget.savedAmount ?? 0) + budget.totalAdditionalIncome)}',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color:
                                    ((budget.savedAmount ?? 0) +
                                            budget.totalAdditionalIncome) >=
                                        0
                                    ? Colors.blue
                                    : Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4.r),
                    child: LinearProgressIndicator(
                      value: spendingPercentage / 100,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                      minHeight: 6.h,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16.h),

              if ((budget.additionalIncomes?.isNotEmpty ?? false)) ...[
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
                            size: 16.sp,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            'Thu nhập bổ sung',
                            style: TextStyle(
                              fontSize: 12.sp,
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
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[800],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      ...budget.additionalIncomes!.take(2).map((income) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: 4.h),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  income.description ?? 'Thu nhập',
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: Colors.green[700],
                                  ),
                                ),
                              ),
                              Text(
                                NumberFormatter.formatCurrency(
                                  income.amount ?? 0,
                                ),
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green[800],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      if (budget.additionalIncomes!.length > 2) ...[
                        Text(
                          '+${budget.additionalIncomes!.length - 2} thu nhập khác',
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: Colors.green[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
              ],

              if ((budget.categoryBudgets?.isNotEmpty ?? false)) ...[
                Text(
                  'Chi tiết theo mục:',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8.h),
                ...budget.categoryBudgets!.take(3).map((categoryBudget) {
                  final categoryColor = categoryBudget.isOverBudget
                      ? Colors.red
                      : categoryBudget.isNearBudgetLimit
                      ? Colors.orange
                      : Colors.green;

                  return Padding(
                    padding: EdgeInsets.only(bottom: 4.h),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            categoryBudget.categoryName ?? 'Không có tên',
                            style: TextStyle(fontSize: 12.sp),
                          ),
                        ),
                        Text(
                          (categoryBudget.spentAmount ?? 0) == 0
                              ? 'Chưa chi/${NumberFormatter.formatCurrency(categoryBudget.allocatedAmount ?? 0)}'
                              : '${NumberFormatter.formatCurrency(categoryBudget.spentAmount ?? 0)}/${NumberFormatter.formatCurrency(categoryBudget.allocatedAmount ?? 0)}',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: categoryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                if ((budget.categoryBudgets?.length ?? 0) > 3)
                  Text(
                    '+${(budget.categoryBudgets?.length ?? 0) - 3} mục khác',
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
                  ),
              ],

              if (isOverBudget) ...[
                SizedBox(height: 12.h),
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning, color: Colors.red, size: 16.sp),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          'Bạn đã chi vượt ngân sách!',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (isNearLimit) ...[
                SizedBox(height: 12.h),
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: Colors.orange, size: 16.sp),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          'Bạn đã chi ${spendingPercentage.toStringAsFixed(1)}% ngân sách',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
