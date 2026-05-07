import '../../../core/utils/number_formatter.dart';
import '../../widgets/expense/expense_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/expense_provider.dart';
import '../../../data/models/expense_model.dart';
import '../../../core/utils/navigation_helper.dart';
import '../expense/add_expense_screen.dart';
import '../expense/edit_expense_screen.dart';
import '../expense/expense_detail_screen.dart';
import '../../widgets/expense/advanced_filter_dialog.dart';

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  String _selectedFilter = 'all';
  String _selectedSort = 'date_desc';
  DateTime? _customStartDate;
  DateTime? _customEndDate;
  ExpenseFilterOptions _advancedFilters = ExpenseFilterOptions();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadExpenses();
    });
  }

  Future<void> _loadExpenses() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final expenseProvider = Provider.of<ExpenseProvider>(
      context,
      listen: false,
    );

    if (authProvider.user != null) {
      await expenseProvider.loadExpenses(authProvider.user!.id);
    }
  }

  void _navigateToAddExpense() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final expenseProvider = Provider.of<ExpenseProvider>(
      context,
      listen: false,
    );

    if (authProvider.user != null) {
      expenseProvider
          .getCurrentMonthBudget(authProvider.user!.id)
          .then((budget) {
            if (mounted) {
              NavigationHelper.navigate(
                context,
                AddExpenseScreen(budgetContext: budget),
              );
            }
          })
          .catchError((e) {
            if (mounted) {
              NavigationHelper.navigate(context, const AddExpenseScreen());
            }
          });
    } else {
      NavigationHelper.navigate(context, const AddExpenseScreen());
    }
  }

  List<ExpenseModel> _getFilteredAndSortedExpenses(
    List<ExpenseModel> expenses,
  ) {
    List<ExpenseModel> filtered = expenses.where((expense) {
      final now = DateTime.now();
      final expenseDate = expense.date;

      bool passesTimeFilter = false;
      switch (_selectedFilter) {
        case 'today':
          passesTimeFilter =
              expenseDate?.year == now.year &&
              expenseDate?.month == now.month &&
              expenseDate?.day == now.day;
          break;
        case 'week':
          final weekAgo = now.subtract(const Duration(days: 7));
          passesTimeFilter = expenseDate?.isAfter(weekAgo) ?? false;
          break;
        case 'month':
          passesTimeFilter =
              expenseDate?.year == now.year && expenseDate?.month == now.month;
          break;
        case 'custom':
          if (_customStartDate == null || _customEndDate == null) {
            passesTimeFilter = false;
          } else {
            final startOfDay = DateTime(
              _customStartDate!.year,
              _customStartDate!.month,
              _customStartDate!.day,
            );
            final endOfDay = DateTime(
              _customEndDate!.year,
              _customEndDate!.month,
              _customEndDate!.day,
              23,
              59,
              59,
            );
            passesTimeFilter =
                expenseDate?.isAfter(
                      startOfDay.subtract(const Duration(seconds: 1)),
                    ) ==
                    true &&
                expenseDate?.isBefore(
                      endOfDay.add(const Duration(seconds: 1)),
                    ) ==
                    true;
          }
          break;
        default:
          passesTimeFilter = true;
      }

      if (!passesTimeFilter) return false;

      if (_advancedFilters.hasActiveFilters) {
        if (_advancedFilters.minAmount != null &&
            (expense.amount ?? 0) < _advancedFilters.minAmount!) {
          return false;
        }
        if (_advancedFilters.maxAmount != null &&
            (expense.amount ?? 0) > _advancedFilters.maxAmount!) {
          return false;
        }

        if (_advancedFilters.selectedCategoryIds.isNotEmpty &&
            !_advancedFilters.selectedCategoryIds.contains(
              expense.categoryId,
            )) {
          return false;
        }

        if (_advancedFilters.searchKeyword != null &&
            _advancedFilters.searchKeyword!.isNotEmpty) {
          final keyword = _advancedFilters.searchKeyword!.toLowerCase();
          final titleMatch =
              expense.title?.toLowerCase().contains(keyword) ?? false;
          final descMatch =
              expense.description?.toLowerCase().contains(keyword) ?? false;
          final categoryMatch =
              expense.categoryName?.toLowerCase().contains(keyword) ?? false;

          if (!titleMatch && !descMatch && !categoryMatch) {
            return false;
          }
        }

        if (_advancedFilters.startDate != null &&
            _advancedFilters.endDate != null) {
          final startOfDay = DateTime(
            _advancedFilters.startDate!.year,
            _advancedFilters.startDate!.month,
            _advancedFilters.startDate!.day,
          );
          final endOfDay = DateTime(
            _advancedFilters.endDate!.year,
            _advancedFilters.endDate!.month,
            _advancedFilters.endDate!.day,
            23,
            59,
            59,
          );

          if (expenseDate == null ||
              expenseDate.isBefore(startOfDay) ||
              expenseDate.isAfter(endOfDay)) {
            return false;
          }
        }
      }

      return true;
    }).toList();

    filtered.sort((a, b) {
      switch (_selectedSort) {
        case 'date_asc':
          return a.date?.compareTo(b.date ?? DateTime.now()) ?? 0;
        case 'amount_desc':
          return b.amount?.compareTo(a.amount ?? 0) ?? 0;
        case 'amount_asc':
          return a.amount?.compareTo(b.amount ?? 0) ?? 0;
        default:
          return b.date?.compareTo(a.date ?? DateTime.now()) ?? 0;
      }
    });

    return filtered;
  }

  double _calculateTotalAmount(List<ExpenseModel> expenses) {
    return expenses.fold(0.0, (sum, expense) => sum + (expense.amount ?? 0));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiêu'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Stack(
            children: [
              IconButton(
                onPressed: _showAdvancedFilter,
                icon: const Icon(Icons.filter_list),
              ),
              if (_advancedFilters.hasActiveFilters)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${_advancedFilters.activeFilterCount}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _selectedSort = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'date_desc',
                child: Row(
                  children: [
                    Icon(Icons.date_range, size: 20),
                    SizedBox(width: 8),
                    Text('Mới nhất'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'date_asc',
                child: Row(
                  children: [
                    Icon(Icons.date_range, size: 20),
                    SizedBox(width: 8),
                    Text('Cũ nhất'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'amount_desc',
                child: Row(
                  children: [
                    Icon(Icons.arrow_downward, size: 20),
                    SizedBox(width: 8),
                    Text('Số tiền giảm dần'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'amount_asc',
                child: Row(
                  children: [
                    Icon(Icons.arrow_upward, size: 20),
                    SizedBox(width: 8),
                    Text('Số tiền tăng dần'),
                  ],
                ),
              ),
            ],
            child: const Icon(Icons.sort),
          ),
          IconButton(
            onPressed: () {
              _navigateToAddExpense();
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildExpenseAnalyticsSection(),
          Container(
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('Tất cả', 'all'),
                      SizedBox(width: 8.w),
                      _buildFilterChip('Hôm nay', 'today'),
                      SizedBox(width: 8.w),
                      _buildFilterChip('Tuần này', 'week'),
                      SizedBox(width: 8.w),
                      _buildFilterChip('Tháng này', 'month'),
                      SizedBox(width: 8.w),
                      _buildCustomFilterChip(),
                    ],
                  ),
                ),

                SizedBox(height: 16.h),

                Consumer<ExpenseProvider>(
                  builder: (context, expenseProvider, child) {
                    final filteredExpenses = _getFilteredAndSortedExpenses(
                      expenseProvider.expenses,
                    );
                    final totalAmount = _calculateTotalAmount(filteredExpenses);

                    return Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).primaryColor,
                            Theme.of(
                              context,
                            ).primaryColor.withValues(alpha: 0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Column(
                        children: [
                          Text(
                            _getFilterTitle(),
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            '₫ ${NumberFormatter.formatNumber(totalAmount)}',
                            style: TextStyle(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            '${filteredExpenses.length} giao dịch',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          Expanded(
            child: Consumer<ExpenseProvider>(
              builder: (context, expenseProvider, child) {
                if (expenseProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                final filteredExpenses = _getFilteredAndSortedExpenses(
                  expenseProvider.expenses,
                );

                if (filteredExpenses.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 80.sp,
                          color: Colors.grey[400],
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'Chưa có chi tiêu nào',
                          style: TextStyle(
                            fontSize: 18.sp,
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

                return RefreshIndicator(
                  onRefresh: _loadExpenses,
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    itemCount: filteredExpenses.length,
                    itemBuilder: (context, index) {
                      final expense = filteredExpenses[index];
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
                            final expenseProvider =
                                Provider.of<ExpenseProvider>(
                                  context,
                                  listen: false,
                                );
                            await expenseProvider.deleteExpense(expense.id);
                          },
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = value;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Colors.grey[200],
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: isSelected ? Colors.white : Colors.grey[700],
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildCustomFilterChip() {
    final isSelected = _selectedFilter == 'custom';
    String label = 'Tùy chọn';

    if (isSelected && _customStartDate != null && _customEndDate != null) {
      label =
          '${_customStartDate!.day}/${_customStartDate!.month} - ${_customEndDate!.day}/${_customEndDate!.month}';
    }

    return GestureDetector(
      onTap: () {
        _showCustomDatePicker();
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Colors.grey[200],
          borderRadius: BorderRadius.circular(20.r),
          border: isSelected
              ? null
              : Border.all(color: Colors.grey[300]!, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.date_range,
              size: 16.sp,
              color: isSelected ? Colors.white : Colors.grey[600],
            ),
            SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                color: isSelected ? Colors.white : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCustomDatePicker() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _customStartDate != null && _customEndDate != null
          ? DateTimeRange(start: _customStartDate!, end: _customEndDate!)
          : null,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(
              context,
            ).colorScheme.copyWith(primary: Theme.of(context).primaryColor),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _customStartDate = picked.start;
        _customEndDate = picked.end;
        _selectedFilter = 'custom';
      });
    }
  }

  String _getFilterTitle() {
    switch (_selectedFilter) {
      case 'today':
        return 'Chi tiêu hôm nay';
      case 'week':
        return 'Chi tiêu tuần này';
      case 'month':
        return 'Chi tiêu tháng này';
      case 'custom':
        if (_customStartDate != null && _customEndDate != null) {
          final startStr =
              '${_customStartDate!.day}/${_customStartDate!.month}/${_customStartDate!.year}';
          final endStr =
              '${_customEndDate!.day}/${_customEndDate!.month}/${_customEndDate!.year}';
          return 'Chi tiêu từ $startStr đến $endStr';
        }
        return 'Chọn khoảng thời gian';
      default:
        return 'Tổng chi tiêu';
    }
  }

  Future<void> _showAdvancedFilter() async {
    final result = await showDialog<ExpenseFilterOptions>(
      context: context,
      builder: (context) =>
          AdvancedFilterDialog(currentFilters: _advancedFilters),
    );

    if (result != null) {
      setState(() {
        _advancedFilters = result;
      });
    }
  }

  Widget _buildExpenseAnalyticsSection() {
    return Consumer<ExpenseProvider>(
      builder: (context, expenseProvider, child) {
        final expenses = expenseProvider.expenses;

        final todayExpenses = expenses
            .where(
              (expense) =>
                  expense.date != null &&
                  _isSameDay(expense.date!, DateTime.now()),
            )
            .toList();

        final weekExpenses = expenses
            .where(
              (expense) =>
                  expense.date != null &&
                  expense.date!.isAfter(
                    DateTime.now().subtract(Duration(days: 7)),
                  ),
            )
            .toList();

        final monthExpenses = expenses
            .where(
              (expense) =>
                  expense.date != null &&
                  expense.date!.year == DateTime.now().year &&
                  expense.date!.month == DateTime.now().month,
            )
            .toList();

        final todaySpending = _calculateTotalAmount(todayExpenses);
        final weekSpending = _calculateTotalAmount(weekExpenses);
        final monthSpending = _calculateTotalAmount(monthExpenses);

        return Card(
          margin: EdgeInsets.all(16.w),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.analytics_outlined,
                      color: Theme.of(context).primaryColor,
                      size: 24.sp,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'Thống kê nhanh',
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
                      child: _buildMiniAnalyticsCard(
                        'Hôm nay',
                        NumberFormatter.formatCurrency(todaySpending),
                        todayExpenses.length,
                        Icons.today,
                        Colors.blue,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: _buildMiniAnalyticsCard(
                        'Tuần này',
                        NumberFormatter.formatCurrency(weekSpending),
                        weekExpenses.length,
                        Icons.date_range,
                        Colors.green,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: _buildMiniAnalyticsCard(
                        'Tháng này',
                        NumberFormatter.formatCurrency(monthSpending),
                        monthExpenses.length,
                        Icons.calendar_month,
                        Colors.orange,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMiniAnalyticsCard(
    String title,
    String amount,
    int count,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20.sp),
          SizedBox(height: 8.h),
          Text(
            title,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            amount,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            '$count giao dịch',
            style: TextStyle(fontSize: 10.sp, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
