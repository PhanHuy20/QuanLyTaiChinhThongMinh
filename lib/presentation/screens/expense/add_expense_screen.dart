import '../../../core/utils/snack_bar_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/expense_provider.dart';
import '../../../core/services/category_service.dart';
import '../../../core/services/cloudinary_service.dart';
import '../../../data/models/expense_model.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/budget_model.dart';
import '../../../core/utils/navigation_helper.dart';
import '../../../core/utils/number_formatter.dart';
import '../../../core/utils/date_utils.dart';
import '../../widgets/budget/budget_overrun_dialog.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class AddExpenseScreen extends StatefulWidget {
  final BudgetModel? budgetContext;

  const AddExpenseScreen({super.key, this.budgetContext});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  CategoryModel? _selectedCategory;
  DateTime _selectedDate = DateTime.now();
  List<CategoryModel> _categories = [];
  final List<File> _selectedImages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _initializeFromBudgetContext();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _initializeFromBudgetContext() {
    if (widget.budgetContext != null) {}
  }

  Future<void> _loadCategories() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user != null) {
      final categoryService = CategoryService();
      try {
        final categories = await categoryService.getCategories(
          authProvider.user!.id,
        );
        setState(() {
          _categories = categories;
          if (_categories.isNotEmpty) {
            _selectedCategory = _categories.first;
          }
        });
      } catch (e) {
        if (mounted) {
          SnackBarHelper.showError('Lỗi tải danh mục: $e');
        }
      }
    }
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

  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();

    final List<XFile> images = await picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images.map((image) => File(image.path)));
      });
    }
  }

  Future<List<String>> _uploadImages() async {
    if (_selectedImages.isEmpty) return [];

    final cloudinaryService = CloudinaryService();
    List<String> uploadedUrls = [];

    for (final imageFile in _selectedImages) {
      try {
        final url = await cloudinaryService.uploadImage(imageFile);
        uploadedUrls.add(url);
      } catch (e) {
        throw 'Lỗi upload ảnh: $e';
      }
    }

    return uploadedUrls;
  }

  Future<void> _saveExpense() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      SnackBarHelper.showError('Vui lòng chọn danh mục');
      return;
    }

    final expenseAmount = NumberFormatter.parseFormattedString(
      _amountController.text,
    );

    if (widget.budgetContext != null) {
      final categoryBudget = widget.budgetContext!.getCategoryBudget(
        _selectedCategory!.id,
      );

      if (categoryBudget != null &&
          expenseAmount > (categoryBudget.allocatedAmount ?? 0)) {
        await _showBudgetOverrunDialog(categoryBudget, expenseAmount);
        return;
      }
    }

    await _proceedWithExpense();
  }

  Future<void> _showBudgetOverrunDialog(
    CategoryBudget categoryBudget,
    double expenseAmount,
  ) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => BudgetOverrunDialog(
        budget: widget.budgetContext!,
        categoryName: categoryBudget.categoryName ?? 'Không có tên',
        categoryBudget: categoryBudget.allocatedAmount ?? 0,
        expenseAmount: expenseAmount,
        onProceedWithReserve: () {
          Navigator.pop(context);
          _proceedWithExpense();
        },
        onCancel: () {
          Navigator.pop(context);
          SnackBarHelper.showMessage('Đã hủy giao dịch chi tiêu');
        },
        onEditAmount: () {
          Navigator.pop(context);

          FocusScope.of(context).requestFocus(FocusNode());
          Future.delayed(const Duration(milliseconds: 300), () {
            _amountController.selection = TextSelection(
              baseOffset: 0,
              extentOffset: _amountController.text.length,
            );
          });
        },
      ),
    );
  }

  Future<void> _proceedWithExpense() async {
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
        List<String> imageUrls = [];
        if (_selectedImages.isNotEmpty) {
          imageUrls = await _uploadImages();
        }

        final expense = ExpenseModel(
          id: '',
          userId: authProvider.user!.id,
          amount: NumberFormatter.parseFormattedString(_amountController.text),
          categoryId: _selectedCategory!.id,
          categoryName: _selectedCategory!.name,
          categoryColor: _selectedCategory!.color,
          description: _descriptionController.text.trim(),
          date: _selectedDate,
          imageUrls: imageUrls,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await expenseProvider.addExpense(expense);

        if (mounted) {
          SnackBarHelper.showMessage('Thêm chi tiêu thành công!');
          NavigationHelper.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        SnackBarHelper.showError('Lỗi thêm chi tiêu: $e');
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
          title: Text(
            widget.budgetContext != null
                ? 'Thêm chi tiêu từ ngân sách'
                : 'Thêm chi tiêu',
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            TextButton(
              onPressed: _isLoading ? null : _saveExpense,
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
                if (widget.budgetContext != null) ...[
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: Colors.blue.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.account_balance_wallet,
                              color: Colors.blue,
                              size: 20.sp,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              'Thêm chi tiêu từ ngân sách',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Ngân sách tháng ${widget.budgetContext!.month?.month}/${widget.budgetContext!.month?.year}',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.blue[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],

                Text(
                  'Số tiền chi tiêu',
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
                    hintText: 'Nhập số tiền chi tiêu',
                    prefixText: '₫ ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập số tiền chi tiêu';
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
                  'Danh mục',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<CategoryModel>(
                      value: _selectedCategory,
                      isExpanded: true,
                      items: _categories.map((category) {
                        return DropdownMenuItem<CategoryModel>(
                          value: category,
                          child: Row(
                            children: [
                              Text(
                                category.icon ?? '',
                                style: TextStyle(fontSize: 20.sp),
                              ),
                              SizedBox(width: 12.w),
                              Text(category.name ?? ''),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (CategoryModel? newValue) {
                        setState(() {
                          _selectedCategory = newValue;
                        });
                      },
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                Text(
                  'Ngày chi tiêu',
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
                  'Mô tả (tùy chọn)',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8.h),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Nhập mô tả chi tiêu...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                Text(
                  'Hóa đơn/Ảnh (tùy chọn)',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8.h),
                InkWell(
                  onTap: _pickImages,
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.add_photo_alternate,
                          size: 32.sp,
                          color: Colors.grey[600],
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Thêm ảnh hóa đơn',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.grey[600],
                          ),
                        ),
                        if (_selectedImages.isNotEmpty) ...[
                          SizedBox(height: 8.h),
                          Text(
                            '${_selectedImages.length} ảnh đã chọn',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                if (_selectedImages.isNotEmpty) ...[
                  SizedBox(height: 12.h),
                  SizedBox(
                    height: 80.h,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _selectedImages.length,
                      itemBuilder: (context, index) {
                        return Container(
                          margin: EdgeInsets.only(right: 8.w),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8.r),
                                child: Image.file(
                                  _selectedImages[index],
                                  width: 80.w,
                                  height: 80.h,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 4.h,
                                right: 4.w,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedImages.removeAt(index);
                                    });
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(2.w),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.close,
                                      size: 16.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],

                SizedBox(height: 30.h),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveExpense,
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
                            'Thêm chi tiêu',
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
