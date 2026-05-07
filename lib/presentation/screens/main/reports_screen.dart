import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/expense_provider.dart';
import '../../../data/models/expense_model.dart';
import '../../../core/utils/currency_formatter.dart';
import 'main_layout.dart';
import '../../widgets/reports/interactive_bar_chart.dart';
import '../../widgets/reports/interactive_pie_chart.dart';
import '../../widgets/reports/month_comparison_chart.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedPeriod = 'month';
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final expenseProvider = Provider.of<ExpenseProvider>(
        context,
        listen: false,
      );

      if (authProvider.user != null) {
        expenseProvider.loadExpenses(authProvider.user!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Báo cáo'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tính năng xuất báo cáo sẽ được triển khai'),
                ),
              );
            },
            icon: const Icon(Icons.share),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _selectedPeriod = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'month', child: Text('Theo tháng')),
              const PopupMenuItem(value: 'year', child: Text('Theo năm')),
            ],
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _selectedPeriod == 'month' ? 'Tháng' : 'Năm',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.arrow_drop_down,
                    color: Theme.of(context).primaryColor,
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () {
              _showDatePicker();
            },
          ),
        ],
      ),
      body: Consumer<ExpenseProvider>(
        builder: (context, expenseProvider, child) {
          if (expenseProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (expenseProvider.expenses.isEmpty) {
            return _buildEmptyState();
          }

          return SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSummarySection(expenseProvider),

                SizedBox(height: 24.h),

                _buildMonthComparisonSection(expenseProvider),

                SizedBox(height: 24.h),

                _buildSpendingTrendSection(expenseProvider),

                SizedBox(height: 24.h),

                _buildInteractivePieChartSection(expenseProvider),

                SizedBox(height: 24.h),

                _buildCategoryBreakdown(expenseProvider),

                SizedBox(height: 24.h),

                _buildDailyExpenseDetails(expenseProvider),

                SizedBox(height: 24.h),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummarySection(ExpenseProvider expenseProvider) {
    double totalAmount = 0;
    int totalTransactions = 0;

    if (_selectedPeriod == 'month') {
      final monthlyExpenses = expenseProvider.getExpensesForMonth(
        _selectedDate,
      );
      totalAmount = monthlyExpenses.fold(
        0.0,
        (sum, expense) => sum + (expense.amount ?? 0),
      );
      totalTransactions = monthlyExpenses.length;
    } else {
      final yearlyExpenses = expenseProvider.getExpensesForYear(_selectedDate);
      totalAmount = yearlyExpenses.fold(
        0.0,
        (sum, expense) => sum + (expense.amount ?? 0),
      );
      totalTransactions = yearlyExpenses.length;
    }

    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            'Tổng chi tiêu',
            CurrencyFormatter.formatCurrency(totalAmount),
            Icons.account_balance_wallet,
            Colors.red,
            onTap: () {
              final mainLayoutState = context
                  .findAncestorStateOfType<MainLayoutState>();
              if (mainLayoutState != null) {
                mainLayoutState.changeTab(1);
              }
            },
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildSummaryCard(
            'Giao dịch',
            totalTransactions.toString(),
            Icons.receipt_long,
            Colors.blue,
            onTap: () {
              final mainLayoutState = context
                  .findAncestorStateOfType<MainLayoutState>();
              if (mainLayoutState != null) {
                mainLayoutState.changeTab(1);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color, {
    VoidCallback? onTap,
  }) {
    return Card(
      elevation: onTap != null ? 2 : 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        splashColor: color.withValues(alpha: 0.1),
        highlightColor: color.withValues(alpha: 0.05),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 32.w,
                    height: 32.w,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(icon, color: color, size: 18.sp),
                  ),
                  const Spacer(),
                  if (onTap != null)
                    Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.grey[400],
                      size: 14.sp,
                    )
                  else
                    Icon(Icons.trending_up, color: Colors.green, size: 16.sp),
                ],
              ),
              SizedBox(height: 12.h),
              Text(
                value,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                title,
                style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMonthComparisonSection(ExpenseProvider expenseProvider) {
    final now = DateTime.now();
    final currentMonthExpenses = expenseProvider.getExpensesForMonth(now);
    final previousMonth = DateTime(now.year, now.month - 1);
    final previousMonthExpenses = expenseProvider.getExpensesForMonth(
      previousMonth,
    );

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.compare_arrows,
                  size: 22.sp,
                  color: Theme.of(context).primaryColor,
                ),
                SizedBox(width: 8.w),
                Text(
                  'So sánh tháng',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            MonthComparisonChart(
              currentMonthExpenses: currentMonthExpenses,
              previousMonthExpenses: previousMonthExpenses,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpendingTrendSection(ExpenseProvider expenseProvider) {
    final expenses = _selectedPeriod == 'month'
        ? expenseProvider.getExpensesForMonth(_selectedDate)
        : expenseProvider.getExpensesForYear(_selectedDate);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.show_chart,
                  size: 22.sp,
                  color: Theme.of(context).primaryColor,
                ),
                SizedBox(width: 8.w),
                Text(
                  'Xu hướng chi tiêu',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              'Nhấn vào cột để xem chi tiết',
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
            SizedBox(height: 16.h),
            InteractiveBarChart(expenses: expenses, period: _selectedPeriod),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractivePieChartSection(ExpenseProvider expenseProvider) {
    final categoryStats = expenseProvider.getCategoryStatistics();
    final expenses = _selectedPeriod == 'month'
        ? expenseProvider.getExpensesForMonth(_selectedDate)
        : expenseProvider.getExpensesForYear(_selectedDate);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.pie_chart,
                  size: 22.sp,
                  color: Theme.of(context).primaryColor,
                ),
                SizedBox(width: 8.w),
                Flexible(
                  child: Text(
                    'Phân bổ chi tiêu theo danh mục',
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              'Nhấn vào danh mục để xem chi tiết',
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
            SizedBox(height: 16.h),
            InteractivePieChart(
              categoryStats: categoryStats,
              expenses: expenses,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBreakdown(ExpenseProvider expenseProvider) {
    final categoryStats = expenseProvider.getCategoryStatistics();

    if (categoryStats.isEmpty) {
      return Card(
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Center(
            child: Text(
              'Chưa có dữ liệu chi tiêu',
              style: TextStyle(fontSize: 16.sp, color: Colors.grey[600]),
            ),
          ),
        ),
      );
    }

    final sortedCategories = categoryStats.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final totalAmount = categoryStats.values.fold(
      0.0,
      (sum, amount) => sum + amount,
    );

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chi tiêu theo danh mục',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Tổng: ${CurrencyFormatter.formatCurrency(totalAmount)}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.red[600],
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              'Tỷ lệ phần trăm trên tổng chi tiêu tháng',
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
            SizedBox(height: 16.h),
            ...sortedCategories.take(5).map((entry) {
              final percentage = (entry.value / totalAmount) * 100;
              return Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: _buildCategoryItem(entry.key, entry.value, percentage),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryItem(String category, double amount, double percentage) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            category,
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
          ),
        ),

        Expanded(
          flex: 3,
          child: Container(
            height: 8.h,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(4.r),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: (percentage / 100).clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ),
          ),
        ),

        SizedBox(width: 8.w),

        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                CurrencyFormatter.formatCurrency(amount),
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
              ),
              Text(
                '${percentage.toStringAsFixed(1)}% tổng',
                style: TextStyle(
                  fontSize: 10.sp,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDailyExpenseDetails(ExpenseProvider expenseProvider) {
    final expenses = _selectedPeriod == 'month'
        ? expenseProvider.getExpensesForMonth(_selectedDate)
        : expenseProvider.getExpensesForYear(_selectedDate);

    if (expenses.isEmpty) {
      return Card(
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Center(
            child: Text(
              'Chưa có dữ liệu chi tiêu',
              style: TextStyle(fontSize: 16.sp, color: Colors.grey[600]),
            ),
          ),
        ),
      );
    }

    Map<String, List<ExpenseModel>> dailyExpenses = {};

    for (final expense in expenses) {
      final date = expense.date ?? DateTime.now();
      final dateKey = _selectedPeriod == 'month'
          ? '${date.day}/${date.month}'
          : '${date.month}/${date.year}';

      dailyExpenses[dateKey] = dailyExpenses[dateKey] ?? [];
      dailyExpenses[dateKey]!.add(expense);
    }

    final sortedDates = dailyExpenses.keys.toList()
      ..sort((a, b) {
        final aParts = a.split('/');
        final bParts = b.split('/');
        final aValue = int.parse(aParts[0]) + (int.parse(aParts[1]) * 100);
        final bValue = int.parse(bParts[0]) + (int.parse(bParts[1]) * 100);
        return bValue.compareTo(aValue);
      });

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _selectedPeriod == 'month'
                  ? 'Chi tiết chi tiêu theo ngày'
                  : 'Chi tiết chi tiêu theo tháng',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16.h),

            ...sortedDates.take(10).map((dateKey) {
              final dayExpenses = dailyExpenses[dateKey]!;
              final dayTotal = dayExpenses.fold(
                0.0,
                (sum, expense) => sum + (expense.amount ?? 0),
              );

              return Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: ExpansionTile(
                  title: Row(
                    children: [
                      Text(
                        dateKey,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        CurrencyFormatter.formatCurrency(dayTotal),
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.red[600],
                        ),
                      ),
                    ],
                  ),
                  children: [
                    ...dayExpenses.map((expense) {
                      return Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 4.h,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 8.w,
                              height: 8.w,
                              decoration: BoxDecoration(
                                color: Color(
                                  expense.categoryColor ??
                                      Colors.grey.toARGB32(),
                                ),
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    expense.categoryName ?? 'Không có danh mục',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  if (expense.description?.isNotEmpty ?? false)
                                    Text(
                                      expense.description!,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Colors.grey[600],
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                ],
                              ),
                            ),
                            Text(
                              CurrencyFormatter.formatCurrency(
                                expense.amount ?? 0,
                              ),
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.red[600],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.analytics_outlined, size: 80.sp, color: Colors.grey[400]),
          SizedBox(height: 16.h),
          Text(
            'Chưa có dữ liệu báo cáo',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Thêm chi tiêu để xem báo cáo',
            style: TextStyle(fontSize: 14.sp, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  void _showDatePicker() {
    showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    ).then((selectedDate) {
      if (selectedDate != null) {
        setState(() {
          _selectedDate = selectedDate;
        });
      }
    });
  }
}
