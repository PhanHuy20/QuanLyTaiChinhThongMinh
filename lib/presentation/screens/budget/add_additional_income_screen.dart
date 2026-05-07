import '../../../core/utils/snack_bar_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/expense_provider.dart';
import '../../../data/models/budget_model.dart';
import '../../../core/services/budget_service.dart';
import '../../../core/utils/navigation_helper.dart';
import '../../../core/utils/number_formatter.dart';
import '../../../core/utils/date_utils.dart';

class AddAdditionalIncomeScreen extends StatefulWidget {
  final BudgetModel budget;

  const AddAdditionalIncomeScreen({super.key, required this.budget});

  @override
  State<AddAdditionalIncomeScreen> createState() =>
      _AddAdditionalIncomeScreenState();
}

class _AddAdditionalIncomeScreenState extends State<AddAdditionalIncomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _sourceController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _sourceController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveAdditionalIncome() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final budgetService = BudgetService();
      final additionalIncome = AdditionalIncome(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        description: _descriptionController.text.trim(),
        amount: NumberFormatter.parseFormattedString(_amountController.text),
        date: _selectedDate,
        source: _sourceController.text.trim().isNotEmpty
            ? _sourceController.text.trim()
            : null,
      );

      await budgetService.addAdditionalIncome(
        widget.budget.id,
        additionalIncome,
      );

      if (mounted) {
        final expenseProvider = Provider.of<ExpenseProvider>(
          context,
          listen: false,
        );
        await expenseProvider.loadBudgets(widget.budget.userId!);

        if (mounted) {
          SnackBarHelper.showMessage(
            'Thêm thu nhập bổ sung thành công! Số tiền: ${NumberFormatter.formatCurrency(additionalIncome.amount ?? 0)}',
          );
          NavigationHelper.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        SnackBarHelper.showError('Lỗi thêm thu nhập: $e');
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
          title: const Text('Thêm thu nhập bổ sung'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            TextButton(
              onPressed: _isLoading ? null : _saveAdditionalIncome,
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
                            'Ngân sách tháng ${widget.budget.month?.month}/${widget.budget.month?.year}',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Ngân sách ban đầu: ${NumberFormatter.formatCurrency(widget.budget.totalAmount ?? 0)}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.green[700],
                        ),
                      ),
                      if ((widget.budget.additionalIncomes?.isNotEmpty ??
                          false)) ...[
                        SizedBox(height: 2.h),
                        Text(
                          'Thu nhập bổ sung: ${NumberFormatter.formatCurrency(widget.budget.totalAdditionalIncome)}',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.green[700],
                          ),
                        ),
                      ],
                      SizedBox(height: 2.h),
                      Text(
                        'Tổng thu nhập: ${NumberFormatter.formatCurrency(widget.budget.totalAvailableAmount)}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[800],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 24.h),

                Text(
                  'Số tiền thu nhập',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8.h),
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    final formatted = NumberFormatter.formatInput(value);
                    if (formatted != value) {
                      _amountController.value = TextEditingValue(
                        text: formatted,
                        selection: TextSelection.collapsed(
                          offset: formatted.length,
                        ),
                      );
                    }
                  },
                  decoration: InputDecoration(
                    hintText: 'Nhập số tiền thu nhập',
                    prefixText: '₫ ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập số tiền thu nhập';
                    }
                    final amount = NumberFormatter.parseFormattedString(value);
                    if (amount <= 0) {
                      return 'Số tiền phải lớn hơn 0';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 20.h),

                Text(
                  'Mô tả thu nhập',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8.h),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Ví dụ: Bán laptop, Tiền thưởng, Làm thêm...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Vui lòng nhập mô tả thu nhập';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 20.h),

                Text(
                  'Ngày nhận thu nhập',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8.h),
                InkWell(
                  onTap: () => _selectDate(context),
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
                          AppDateUtils.formatDate(_selectedDate),
                          style: TextStyle(fontSize: 16.sp),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                Text(
                  'Nguồn thu nhập (tùy chọn)',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8.h),
                TextFormField(
                  controller: _sourceController,
                  decoration: InputDecoration(
                    hintText: 'Ví dụ: Facebook Marketplace, Công ty ABC...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),

                SizedBox(height: 30.h),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveAdditionalIncome,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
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
                            'Thêm thu nhập bổ sung',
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
