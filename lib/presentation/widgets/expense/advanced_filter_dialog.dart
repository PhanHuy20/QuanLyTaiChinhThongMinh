import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/services/category_service.dart';
import '../../../data/models/category_model.dart';

class ExpenseFilterOptions {
  double? minAmount;
  double? maxAmount;
  List<String> selectedCategoryIds;
  String? searchKeyword;
  DateTime? startDate;
  DateTime? endDate;

  ExpenseFilterOptions({
    this.minAmount,
    this.maxAmount,
    this.selectedCategoryIds = const [],
    this.searchKeyword,
    this.startDate,
    this.endDate,
  });

  bool get hasActiveFilters {
    return minAmount != null ||
        maxAmount != null ||
        selectedCategoryIds.isNotEmpty ||
        (searchKeyword?.isNotEmpty ?? false) ||
        startDate != null ||
        endDate != null;
  }

  int get activeFilterCount {
    int count = 0;
    if (minAmount != null || maxAmount != null) count++;
    if (selectedCategoryIds.isNotEmpty) count++;
    if (searchKeyword?.isNotEmpty ?? false) count++;
    if (startDate != null || endDate != null) count++;
    return count;
  }

  ExpenseFilterOptions copyWith({
    double? minAmount,
    double? maxAmount,
    List<String>? selectedCategoryIds,
    String? searchKeyword,
    DateTime? startDate,
    DateTime? endDate,
    bool clearMinAmount = false,
    bool clearMaxAmount = false,
    bool clearKeyword = false,
    bool clearDates = false,
  }) {
    return ExpenseFilterOptions(
      minAmount: clearMinAmount ? null : (minAmount ?? this.minAmount),
      maxAmount: clearMaxAmount ? null : (maxAmount ?? this.maxAmount),
      selectedCategoryIds: selectedCategoryIds ?? this.selectedCategoryIds,
      searchKeyword: clearKeyword
          ? null
          : (searchKeyword ?? this.searchKeyword),
      startDate: clearDates ? null : (startDate ?? this.startDate),
      endDate: clearDates ? null : (endDate ?? this.endDate),
    );
  }

  void clear() {
    minAmount = null;
    maxAmount = null;
    selectedCategoryIds = [];
    searchKeyword = null;
    startDate = null;
    endDate = null;
  }
}

class AdvancedFilterDialog extends StatefulWidget {
  final ExpenseFilterOptions currentFilters;

  const AdvancedFilterDialog({super.key, required this.currentFilters});

  @override
  State<AdvancedFilterDialog> createState() => _AdvancedFilterDialogState();
}

class _AdvancedFilterDialogState extends State<AdvancedFilterDialog> {
  late TextEditingController _minAmountController;
  late TextEditingController _maxAmountController;
  late TextEditingController _searchController;
  late List<String> _selectedCategoryIds;
  DateTime? _startDate;
  DateTime? _endDate;
  List<CategoryModel> _categories = [];

  @override
  void initState() {
    super.initState();
    _minAmountController = TextEditingController(
      text: widget.currentFilters.minAmount?.toString() ?? '',
    );
    _maxAmountController = TextEditingController(
      text: widget.currentFilters.maxAmount?.toString() ?? '',
    );
    _searchController = TextEditingController(
      text: widget.currentFilters.searchKeyword ?? '',
    );
    _selectedCategoryIds = List.from(widget.currentFilters.selectedCategoryIds);
    _startDate = widget.currentFilters.startDate;
    _endDate = widget.currentFilters.endDate;

    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user != null) {
      final categoryService = CategoryService();
      final categories = await categoryService.getCategories(
        authProvider.user!.id,
      );
      if (mounted) {
        setState(() {
          _categories = categories;
        });
      }
    }
  }

  @override
  void dispose() {
    _minAmountController.dispose();
    _maxAmountController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildSearchSection(),
                    SizedBox(height: 20.h),
                    _buildAmountRangeSection(),
                    SizedBox(height: 20.h),
                    _buildCategorySection(),
                    SizedBox(height: 20.h),
                    _buildDateRangeSection(),
                  ],
                ),
              ),
            ),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16.r),
          topRight: Radius.circular(16.r),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.filter_list, color: Colors.white, size: 24.sp),
          SizedBox(width: 12.w),
          Text(
            'Bộ lọc nâng cao',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: Icon(Icons.close, color: Colors.white, size: 24.sp),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.search,
              size: 20.sp,
              color: Theme.of(context).primaryColor,
            ),
            SizedBox(width: 8.w),
            Text(
              'Tìm kiếm',
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Tìm theo tiêu đề, mô tả...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      setState(() {
                        _searchController.clear();
                      });
                    },
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            filled: true,
            fillColor: Colors.grey[100],
          ),
          onChanged: (value) {
            setState(() {});
          },
        ),
      ],
    );
  }

  Widget _buildAmountRangeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.attach_money,
              size: 20.sp,
              color: Theme.of(context).primaryColor,
            ),
            SizedBox(width: 8.w),
            Text(
              'Khoảng số tiền',
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _minAmountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Từ',
                  hintText: '0',
                  prefixText: '₫ ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Icon(Icons.arrow_forward, color: Colors.grey[600]),
            ),
            Expanded(
              child: TextField(
                controller: _maxAmountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Đến',
                  hintText: 'Không giới hạn',
                  prefixText: '₫ ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCategorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.category,
              size: 20.sp,
              color: Theme.of(context).primaryColor,
            ),
            SizedBox(width: 8.w),
            Text(
              'Danh mục',
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            if (_selectedCategoryIds.isNotEmpty)
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedCategoryIds.clear();
                  });
                },
                child: Text('Xóa tất cả', style: TextStyle(fontSize: 12.sp)),
              ),
          ],
        ),
        SizedBox(height: 12.h),
        if (_categories.isEmpty)
          Center(
            child: Padding(
              padding: EdgeInsets.all(20.h),
              child: Text(
                'Chưa có danh mục nào',
                style: TextStyle(color: Colors.grey[600], fontSize: 14.sp),
              ),
            ),
          )
        else
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: _categories.map((category) {
              final isSelected = _selectedCategoryIds.contains(category.id);
              return FilterChip(
                selected: isSelected,
                label: Text(category.name ?? 'Không tên'),
                avatar: isSelected
                    ? null
                    : Icon(
                        IconData(
                          _parseIconCode(category.icon),
                          fontFamily: 'MaterialIcons',
                        ),
                        size: 18.sp,
                        color: Color(category.color ?? Colors.grey.toARGB32()),
                      ),
                selectedColor: Color(
                  category.color ?? Colors.grey.toARGB32(),
                ).withValues(alpha: 0.3),
                checkmarkColor: Color(category.color ?? Colors.grey.toARGB32()),
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedCategoryIds.add(category.id);
                    } else {
                      _selectedCategoryIds.remove(category.id);
                    }
                  });
                },
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildDateRangeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.date_range,
              size: 20.sp,
              color: Theme.of(context).primaryColor,
            ),
            SizedBox(width: 8.w),
            Text(
              'Khoảng thời gian',
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        InkWell(
          onTap: _selectDateRange,
          borderRadius: BorderRadius.circular(12.r),
          child: Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(12.r),
              color: Colors.grey[100],
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 20.sp,
                  color: Colors.grey[700],
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    _startDate != null && _endDate != null
                        ? '${_startDate!.day}/${_startDate!.month}/${_startDate!.year} - ${_endDate!.day}/${_endDate!.month}/${_endDate!.year}'
                        : 'Chọn khoảng thời gian',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: _startDate != null && _endDate != null
                          ? Colors.black87
                          : Colors.grey[600],
                    ),
                  ),
                ),
                if (_startDate != null && _endDate != null)
                  IconButton(
                    icon: Icon(Icons.clear, size: 20.sp),
                    onPressed: () {
                      setState(() {
                        _startDate = null;
                        _endDate = null;
                      });
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(top: BorderSide(color: Colors.grey[300]!, width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                setState(() {
                  _minAmountController.clear();
                  _maxAmountController.clear();
                  _searchController.clear();
                  _selectedCategoryIds.clear();
                  _startDate = null;
                  _endDate = null;
                });
              },
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                'Xóa bộ lọc',
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: () {
                final filters = ExpenseFilterOptions(
                  minAmount: _minAmountController.text.isNotEmpty
                      ? double.tryParse(_minAmountController.text)
                      : null,
                  maxAmount: _maxAmountController.text.isNotEmpty
                      ? double.tryParse(_maxAmountController.text)
                      : null,
                  selectedCategoryIds: List.from(_selectedCategoryIds),
                  searchKeyword: _searchController.text.isNotEmpty
                      ? _searchController.text
                      : null,
                  startDate: _startDate,
                  endDate: _endDate,
                );
                Navigator.pop(context, filters);
              },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                'Áp dụng',
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  int _parseIconCode(String? iconString) {
    if (iconString == null || iconString.isEmpty) {
      return 0xe88a;
    }

    try {
      if (iconString.startsWith('0x') || iconString.startsWith('0X')) {
        return int.parse(iconString, radix: 16);
      } else {
        return int.parse(iconString);
      }
    } catch (e) {
      return 0xe88a;
    }
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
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
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }
}
