import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../data/models/expense_model.dart';
import '../../../core/utils/currency_formatter.dart';

class InteractivePieChart extends StatefulWidget {
  final Map<String, double> categoryStats;
  final List<ExpenseModel> expenses;

  const InteractivePieChart({
    super.key,
    required this.categoryStats,
    required this.expenses,
  });

  @override
  State<InteractivePieChart> createState() => _InteractivePieChartState();
}

class _InteractivePieChartState extends State<InteractivePieChart> {
  int _touchedIndex = -1;
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    if (widget.categoryStats.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(32.h),
          child: Text(
            'Chưa có dữ liệu',
            style: TextStyle(fontSize: 16.sp, color: Colors.grey[600]),
          ),
        ),
      );
    }

    final sortedCategories = widget.categoryStats.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topCategories = sortedCategories.take(6).toList();
    final othersAmount = sortedCategories
        .skip(6)
        .fold(0.0, (sum, entry) => sum + entry.value);

    if (othersAmount > 0) {
      topCategories.add(MapEntry('Khác', othersAmount));
    }

    final totalAmount = topCategories.fold(
      0.0,
      (sum, entry) => sum + entry.value,
    );

    final colors = [
      Colors.red[400]!,
      Colors.blue[400]!,
      Colors.green[400]!,
      Colors.orange[400]!,
      Colors.purple[400]!,
      Colors.teal[400]!,
      Colors.grey[400]!,
    ];

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 180.w,
                height: 180.h,
                child: PieChart(
                  PieChartData(
                    pieTouchData: PieTouchData(
                      touchCallback: (FlTouchEvent event, pieTouchResponse) {
                        setState(() {
                          if (!event.isInterestedForInteractions ||
                              pieTouchResponse == null ||
                              pieTouchResponse.touchedSection == null) {
                            _touchedIndex = -1;
                            _selectedCategory = null;
                            return;
                          }
                          final index = pieTouchResponse
                              .touchedSection!
                              .touchedSectionIndex;
                          _touchedIndex = index;
                          _selectedCategory =
                              index >= 0 && index < topCategories.length
                              ? topCategories[index].key
                              : null;
                        });
                      },
                    ),
                    sectionsSpace: 2,
                    centerSpaceRadius: 35,
                    sections: topCategories.asMap().entries.map((entry) {
                      final index = entry.key;
                      final categoryEntry = entry.value;
                      final percentage =
                          (categoryEntry.value / totalAmount) * 100;
                      final isTouched = index == _touchedIndex;

                      return PieChartSectionData(
                        color: colors[index % colors.length],
                        value: categoryEntry.value,
                        title: '${percentage.toStringAsFixed(1)}%',
                        radius: isTouched ? 60 : 50,
                        titleStyle: TextStyle(
                          fontSize: isTouched ? 12.sp : 9.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        badgeWidget: isTouched
                            ? Container(
                                padding: EdgeInsets.all(4.w),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.2,
                                      ),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.arrow_outward,
                                  size: 16.sp,
                                  color: colors[index % colors.length],
                                ),
                              )
                            : null,
                        badgePositionPercentageOffset: 1.3,
                      );
                    }).toList(),
                  ),
                ),
              ),

              SizedBox(width: 24.w),

              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: topCategories.asMap().entries.map((entry) {
                    final index = entry.key;
                    final categoryEntry = entry.value;
                    final percentage =
                        (categoryEntry.value / totalAmount) * 100;
                    final isTouched = index == _touchedIndex;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (_touchedIndex == index) {
                            _touchedIndex = -1;
                            _selectedCategory = null;
                          } else {
                            _touchedIndex = index;
                            _selectedCategory = categoryEntry.key;
                          }
                        });
                      },
                      child: Container(
                        margin: EdgeInsets.only(bottom: 8.h),
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: isTouched
                              ? colors[index % colors.length].withValues(
                                  alpha: 0.1,
                                )
                              : null,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 10.w,
                              height: 10.w,
                              decoration: BoxDecoration(
                                color: colors[index % colors.length],
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: 6.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    categoryEntry.key,
                                    style: TextStyle(
                                      fontSize: isTouched ? 13.sp : 12.sp,
                                      fontWeight: isTouched
                                          ? FontWeight.bold
                                          : FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${percentage.toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),

        if (_selectedCategory != null) ...[
          SizedBox(height: 20.h),
          _buildCategoryDetails(_selectedCategory!),
        ],
      ],
    );
  }

  Widget _buildCategoryDetails(String categoryName) {
    final categoryExpenses =
        widget.expenses
            .where((expense) => expense.categoryName == categoryName)
            .toList()
          ..sort((a, b) => (b.amount ?? 0).compareTo(a.amount ?? 0));

    final totalAmount = categoryExpenses.fold(
      0.0,
      (sum, expense) => sum + (expense.amount ?? 0),
    );

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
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
                categoryName,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              const Spacer(),
              Text(
                CurrencyFormatter.formatCurrency(totalAmount),
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.red[600],
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            '${categoryExpenses.length} giao dịch',
            style: TextStyle(fontSize: 13.sp, color: Colors.grey[600]),
          ),
          SizedBox(height: 12.h),
          ...categoryExpenses.take(5).map((expense) {
            return Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Row(
                children: [
                  Container(
                    width: 6.w,
                    height: 6.w,
                    decoration: BoxDecoration(
                      color: Color(
                        expense.categoryColor ?? Colors.grey.toARGB32(),
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (expense.title?.isNotEmpty ?? false)
                          Text(
                            expense.title!,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        if (expense.description?.isNotEmpty ?? false)
                          Text(
                            expense.description!,
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.grey[600],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        Text(
                          '${expense.date?.day}/${expense.date?.month}/${expense.date?.year}',
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    CurrencyFormatter.formatCurrency(expense.amount ?? 0),
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
            );
          }),
          if (categoryExpenses.length > 5)
            Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Text(
                '+ ${categoryExpenses.length - 5} giao dịch khác',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
