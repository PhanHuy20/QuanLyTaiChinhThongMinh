import '../../../core/utils/snack_bar_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/expense_provider.dart';
import '../../../data/models/budget_model.dart';
import '../../../core/utils/navigation_helper.dart';
import '../../widgets/budget/monthly_budget_card.dart';
import 'create_monthly_budget_screen.dart';
import 'monthly_budget_detail_screen.dart';

class BudgetListScreen extends StatefulWidget {
  const BudgetListScreen({super.key});

  @override
  State<BudgetListScreen> createState() => _BudgetListScreenState();
}

class _BudgetListScreenState extends State<BudgetListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBudgets();
    });
  }

  Future<void> _loadBudgets() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final expenseProvider = Provider.of<ExpenseProvider>(
      context,
      listen: false,
    );

    if (authProvider.user != null) {
      await expenseProvider.loadBudgets(authProvider.user!.id);
    }
  }

  Future<void> _deleteBudget(BudgetModel budget) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa ngân sách'),
        content: Text(
          'Bạn có chắc chắn muốn xóa ngân sách tháng ${budget.month?.month}/${budget.month?.year}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final expenseProvider = Provider.of<ExpenseProvider>(
        context,
        listen: false,
      );
      try {
        await expenseProvider.deleteBudget(budget.id);
        if (mounted) {
          SnackBarHelper.showMessage('Xóa ngân sách thành công!');
        }
      } catch (e) {
        if (mounted) {
          SnackBarHelper.showError('Lỗi xóa ngân sách: $e');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý ngân sách'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              NavigationHelper.navigate(
                context,
                const CreateMonthlyBudgetScreen(),
              );
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Consumer<ExpenseProvider>(
        builder: (context, expenseProvider, child) {
          if (expenseProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (expenseProvider.budgets.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 80.sp,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'Chưa có ngân sách nào',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Tạo ngân sách để theo dõi chi tiêu',
                    style: TextStyle(fontSize: 14.sp, color: Colors.grey[500]),
                  ),
                  SizedBox(height: 24.h),
                  ElevatedButton.icon(
                    onPressed: () {
                      NavigationHelper.navigate(
                        context,
                        const CreateMonthlyBudgetScreen(),
                      );
                    },
                    icon: const Icon(Icons.calendar_month),
                    label: const Text('Tạo ngân sách tháng'),
                  ),
                ],
              ),
            );
          }

          final monthlyBudgets = expenseProvider.budgets
              .where((b) => b.isMonthlyBudget)
              .toList();

          return RefreshIndicator(
            onRefresh: _loadBudgets,
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [

                if (monthlyBudgets.isNotEmpty) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_month,
                        size: 20.sp,
                        color: Colors.blue,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'Ngân sách tháng',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  ...monthlyBudgets.map((budget) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: Dismissible(
                        key: Key(budget.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        confirmDismiss: (direction) async {
                          return await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Xóa ngân sách'),
                                  content: Text(
                                    'Bạn có chắc chắn muốn xóa ngân sách tháng ${budget.month?.month}/${budget.month?.year}?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text('Hủy'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text(
                                        'Xóa',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                              ) ??
                              false;
                        },
                        onDismissed: (direction) {
                          _deleteBudget(budget);
                        },
                        child: MonthlyBudgetCard(
                          budget: budget,
                          onTap: () {

                            NavigationHelper.navigate(
                              context,
                              MonthlyBudgetDetailScreen(budget: budget),
                            );
                          },
                        ),
                      ),
                    );
                  }),
                ],
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: "budget_list_fab",
        onPressed: () {
          NavigationHelper.navigate(context, const CreateMonthlyBudgetScreen());
        },
        child: const Icon(Icons.calendar_month),
      ),
    );
  }
}
