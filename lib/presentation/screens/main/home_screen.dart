import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/expense_provider.dart';
import '../../../data/models/budget_model.dart';
import '../../../core/utils/navigation_helper.dart';
import '../../../core/utils/number_formatter.dart';
import '../../widgets/expense/expense_card.dart';
import '../../widgets/budget/monthly_budget_card.dart';
import '../budget/budget_list_screen.dart';
import '../budget/create_monthly_budget_screen.dart';
import '../budget/monthly_budget_detail_screen.dart';
import '../expense/edit_expense_screen.dart';
import '../expense/expense_detail_screen.dart';
import '../expense/add_expense_screen.dart';
import 'main_layout.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final expenseProvider = Provider.of<ExpenseProvider>(
        context,
        listen: false,
      );
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      if (authProvider.user != null) {
        expenseProvider.loadExpenses(authProvider.user!.id);
        expenseProvider.loadBudgets(authProvider.user!.id);
      }
    });
  }

  void _navigateToAddBudget() {
    NavigationHelper.navigate(context, const CreateMonthlyBudgetScreen());
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 12) {
      return 'Chào buổi sáng';
    } else if (hour >= 12 && hour < 13) {
      return 'Chào buổi trưa';
    } else if (hour >= 13 && hour < 18) {
      return 'Chào buổi chiều';
    } else {
      return 'Chào buổi tối';
    }
  }

  String _getGreetingEmoji() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 12) {
      return '🌅';
    } else if (hour >= 12 && hour < 13) {
      return '☀️';
    } else if (hour >= 13 && hour < 18) {
      return '🌤️';
    } else {
      return '🌙';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          _buildFixedAppBar(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: _buildDateSection(),
          ),
          SizedBox(height: 20.h),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                final expenseProvider = Provider.of<ExpenseProvider>(
                  context,
                  listen: false,
                );
                final authProvider = Provider.of<AuthProvider>(
                  context,
                  listen: false,
                );

                if (authProvider.user != null) {
                  await expenseProvider.loadExpenses(authProvider.user!.id);
                }
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildQuickActionsSection(),

                    SizedBox(height: 24.h),

                    _buildQuickStatsSection(),

                    SizedBox(height: 32.h),

                    _buildTodayGoalSection(),

                    SizedBox(height: 24.h),

                    _buildBudgetOverviewSection(),

                    SizedBox(height: 24.h),

                    _buildBudgetWarningSection(),

                    SizedBox(height: 24.h),

                    _buildRecentExpensesSection(),

                    SizedBox(height: 24.h),

                    _buildSmartInsightsSection(),

                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFixedAppBar() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.indigo[600]!, Colors.blue[600]!],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _getGreetingEmoji(),
                              style: TextStyle(fontSize: 14.sp),
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              _getGreeting(),
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.white.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Consumer<AuthProvider>(
                        builder: (context, authProvider, child) {
                          final userName =
                              authProvider.user?.displayName ?? 'Người dùng';
                          return Text(
                            userName,
                            style: TextStyle(
                              fontSize: 24.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      return GestureDetector(
                        onTap: () => _navigateToSettings(),
                        child: Container(
                          width: 52.w,
                          height: 52.w,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withValues(alpha: 0.25),
                                Colors.white.withValues(alpha: 0.15),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(26.r),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              authProvider.user?.displayName?.isNotEmpty == true
                                  ? authProvider.user!.displayName![0]
                                        .toUpperCase()
                                  : 'U',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateSection() {
    final now = DateTime.now();
    final weekday = [
      'Chủ nhật',
      'Thứ 2',
      'Thứ 3',
      'Thứ 4',
      'Thứ 5',
      'Thứ 6',
      'Thứ 7',
    ][now.weekday % 7];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.blue[50]!],
        ),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.blue[100]!, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.indigo[400]!, Colors.blue[500]!],
              ),
              borderRadius: BorderRadius.circular(18.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.indigo.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(Icons.calendar_today, color: Colors.white, size: 28.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hôm nay',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '$weekday, ${now.day} tháng ${now.month}',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Năm ${now.year}',
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green[50]!, Colors.teal[50]!],
              ),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: Colors.green[200]!, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Text('💡', style: TextStyle(fontSize: 18.sp)),
                SizedBox(height: 4.h),
                Text(
                  'Chi tiêu\nthông minh',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.green[700],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 16.h),
          child: Text(
            'Tổng quan nhanh',
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Consumer<ExpenseProvider>(
                builder: (context, expenseProvider, child) {
                  return _buildModernStatsCard(
                    title: 'Hôm nay',
                    amount: expenseProvider.todayExpenses,
                    icon: Icons.today,
                    color: Colors.red,
                    bgColor: Colors.red[50]!,
                  );
                },
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Consumer<ExpenseProvider>(
                builder: (context, expenseProvider, child) {
                  return _buildModernStatsCard(
                    title: 'Tháng này',
                    amount: expenseProvider.monthExpenses,
                    icon: Icons.calendar_month,
                    color: Colors.orange,
                    bgColor: Colors.orange[50]!,
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildModernStatsCard({
    required String title,
    required double amount,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(icon, color: color, size: 20.sp),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  'VND',
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Text(
            title,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            '${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}đ',
            style: TextStyle(
              fontSize: 18.sp,
              color: Colors.grey[800],
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetOverviewSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 16.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ngân sách',
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: TextButton(
                      onPressed: () {
                        NavigationHelper.navigate(
                          context,
                          const BudgetListScreen(),
                        );
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Xem tất cả',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.blue[600],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: TextButton(
                      onPressed: () {
                        _navigateToAddBudget();
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Tạo mới',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.green[600],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        Consumer<ExpenseProvider>(
          builder: (context, expenseProvider, child) {
            final authProvider = Provider.of<AuthProvider>(
              context,
              listen: false,
            );
            final currentMonth = DateTime.now();
            final currentMonthBudget = expenseProvider.budgets.firstWhere(
              (budget) =>
                  budget.isMonthlyBudget &&
                  budget.month?.year == currentMonth.year &&
                  budget.month?.month == currentMonth.month,
              orElse: () => BudgetModel(
                id: '',
                userId: authProvider.user?.id ?? '',
                totalAmount: 0,
                spentAmount: 0,
                savedAmount: 0,
                month: currentMonth,
                categoryBudgets: [],
                isActive: false,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ),
            );

            return FutureBuilder<double>(
              future: _getPreviousMonthBalance(
                expenseProvider,
                currentMonthBudget.userId ?? '',
                currentMonth,
              ),
              builder: (context, snapshot) {
                final previousMonthBalance = snapshot.data ?? 0.0;

                if (currentMonthBudget.id.isEmpty) {
                  if (previousMonthBalance > 0) {
                    // Show previous month balance even without current month budget
                    return MonthlyBudgetCard(
                      budget: currentMonthBudget,
                      previousMonthBalance: previousMonthBalance,
                      onTap: () {
                        _navigateToAddBudget();
                      },
                    );
                  } else {
                    // No budget and no previous balance
                    return Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.account_balance_wallet_outlined,
                            size: 48.sp,
                            color: Colors.grey[400],
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            'Chưa có ngân sách tháng này',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'Tạo ngân sách tháng để theo dõi chi tiêu',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.grey[500],
                            ),
                          ),
                          SizedBox(height: 16.h),
                          ElevatedButton(
                            onPressed: () {
                              _navigateToAddBudget();
                            },
                            child: const Text('Tạo ngân sách tháng'),
                          ),
                        ],
                      ),
                    );
                  }
                }

                return MonthlyBudgetCard(
                  budget: currentMonthBudget,
                  previousMonthBalance: previousMonthBalance,
                  onTap: () {
                    NavigationHelper.navigate(
                      context,
                      MonthlyBudgetDetailScreen(budget: currentMonthBudget),
                    );
                  },
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildRecentExpensesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 16.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Chi tiêu gần đây',
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.purple[50],
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: TextButton(
                  onPressed: () {
                    final mainLayout = context
                        .findAncestorStateOfType<MainLayoutState>();
                    if (mainLayout != null) {
                      mainLayout.changeTab(1);
                    }
                  },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Xem tất cả',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.purple[600],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        Consumer<ExpenseProvider>(
          builder: (context, expenseProvider, child) {
            if (expenseProvider.recentExpenses.isEmpty) {
              return Container(
                width: double.infinity,
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 48.sp,
                      color: Colors.grey[400],
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'Chưa có chi tiêu nào',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Bắt đầu ghi lại chi tiêu của bạn',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: expenseProvider.recentExpenses.take(5).map((expense) {
                return Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: ExpenseCard(
                    expense: expense,
                    onTap: () {
                      NavigationHelper.navigate(
                        context,
                        ExpenseDetailScreen(expense: expense),
                      );
                    },
                    onEdit: () {
                      NavigationHelper.navigate(
                        context,
                        EditExpenseScreen(expense: expense),
                      );
                    },
                    onDelete: () async {
                      final expenseProvider = Provider.of<ExpenseProvider>(
                        context,
                        listen: false,
                      );
                      await expenseProvider.deleteExpense(expense.id);
                    },
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBudgetWarningSection() {
    return Consumer<ExpenseProvider>(
      builder: (context, expenseProvider, child) {
        final budgets = expenseProvider.budgets;
        final currentMonthBudget = budgets.isNotEmpty ? budgets.first : null;

        if (currentMonthBudget != null &&
            currentMonthBudget.hasNegativeReserve) {
          return Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: Colors.red[200]!, width: 1),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.red[600],
                  size: 24.sp,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cảnh báo ngân sách',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.red[800],
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Số dư dự phòng đang âm: ${NumberFormatter.formatCurrency((currentMonthBudget.savedAmount ?? 0) + currentMonthBudget.totalAdditionalIncome)}',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.red[700],
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Hãy kiểm tra lại chi tiêu hoặc thêm thu nhập bổ sung',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.red[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildQuickActionsSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.flash_on,
                  color: Theme.of(context).primaryColor,
                  size: 24.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  'Thao tác nhanh',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: _buildQuickActionButton(
                    '💰',
                    'Thêm chi tiêu',
                    Colors.green,
                    () => _navigateToAddExpense(),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _buildQuickActionButton(
                    '📊',
                    'Tạo ngân sách',
                    Colors.blue,
                    () => _navigateToAddBudget(),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: _buildQuickActionButton(
                    '📈',
                    'Xem báo cáo',
                    Colors.orange,
                    () => _navigateToReports(),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _buildQuickActionButton(
                    '⚙️',
                    'Cài đặt',
                    Colors.purple,
                    () => _navigateToSettings(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(
    String emoji,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 12.w),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
        ),
        child: Column(
          children: [
            Text(emoji, style: TextStyle(fontSize: 24.sp)),
            SizedBox(height: 8.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayGoalSection() {
    return Consumer<ExpenseProvider>(
      builder: (context, expenseProvider, child) {
        final todayExpenses = expenseProvider.expenses
            .where(
              (expense) =>
                  expense.date != null &&
                  _isSameDay(expense.date!, DateTime.now()),
            )
            .toList();

        final todaySpending = todayExpenses.fold(
          0.0,
          (sum, expense) => sum + (expense.amount ?? 0),
        );

        double dailyGoal = 0;

        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.track_changes, color: Colors.blue, size: 24.sp),
                    SizedBox(width: 8.w),
                    Text(
                      'Mục tiêu hôm nay',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Đã chi:',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      NumberFormatter.formatCurrency(todaySpending),
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: todaySpending > dailyGoal
                            ? Colors.red
                            : Colors.green,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                SizedBox(height: 12.h),
                LinearProgressIndicator(
                  value: 0.5,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Chi tiêu hôm nay',
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSmartInsightsSection() {
    return Consumer<ExpenseProvider>(
      builder: (context, expenseProvider, child) {
        final insights = _generateInsights(expenseProvider);

        if (insights.isEmpty) return SizedBox.shrink();

        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      color: Colors.orange,
                      size: 24.sp,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'Gợi ý thông minh',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                ...insights.map((insight) => _buildInsightItem(insight)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInsightItem(Map<String, dynamic> insight) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Icon(insight['icon'], color: insight['color'], size: 20.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              insight['message'],
              style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _generateInsights(
    ExpenseProvider expenseProvider,
  ) {
    final insights = <Map<String, dynamic>>[];

    final todayExpenses = expenseProvider.expenses
        .where(
          (expense) =>
              expense.date != null && _isSameDay(expense.date!, DateTime.now()),
        )
        .toList();

    if (todayExpenses.isEmpty) {
      insights.add({
        'icon': Icons.add_circle_outline,
        'color': Colors.blue,
        'message':
            'Bạn chưa ghi lại chi tiêu nào hôm nay. Hãy thêm chi tiêu đầu tiên!',
      });
    }

    final weekExpenses = expenseProvider.expenses
        .where(
          (expense) =>
              expense.date != null &&
              expense.date!.isAfter(DateTime.now().subtract(Duration(days: 7))),
        )
        .toList();

    if (weekExpenses.length > 10) {
      insights.add({
        'icon': Icons.trending_up,
        'color': Colors.green,
        'message':
            'Tuyệt vời! Bạn đã ghi lại ${weekExpenses.length} giao dịch trong tuần này.',
      });
    }

    final totalSpending = expenseProvider.expenses.fold(
      0.0,
      (sum, expense) => sum + (expense.amount ?? 0),
    );
    if (totalSpending > 1000000) {
      insights.add({
        'icon': Icons.analytics,
        'color': Colors.purple,
        'message':
            'Bạn đã chi tiêu ${NumberFormatter.formatCurrency(totalSpending)} tổng cộng.',
      });
    }

    return insights;
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  void _navigateToAddExpense() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.user != null) {
      NavigationHelper.navigate(context, AddExpenseScreen(budgetContext: null));
    }
  }

  void _navigateToReports() {
    final mainLayoutState = context.findAncestorStateOfType<MainLayoutState>();
    mainLayoutState?.changeTab(2);
  }

  void _navigateToSettings() {
    final mainLayoutState = context.findAncestorStateOfType<MainLayoutState>();
    mainLayoutState?.changeTab(3);
  }

  Future<double> _getPreviousMonthBalance(
    ExpenseProvider expenseProvider,
    String userId,
    DateTime currentMonth,
  ) async {
    try {
      return await expenseProvider.getPreviousMonthRemainingAmount(
        userId,
        currentMonth,
      );
    } catch (e) {
      return 0.0;
    }
  }
}
