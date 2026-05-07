import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../data/models/expense_model.dart';
import '../../../core/utils/currency_formatter.dart';

class MonthComparisonChart extends StatelessWidget {
  final List<ExpenseModel> currentMonthExpenses;
  final List<ExpenseModel> previousMonthExpenses;

  const MonthComparisonChart({
    super.key,
    required this.currentMonthExpenses,
    required this.previousMonthExpenses,
  });

  @override
  Widget build(BuildContext context) {
    final currentTotal = currentMonthExpenses.fold(
      0.0,
      (sum, expense) => sum + (expense.amount ?? 0),
    );
    final previousTotal = previousMonthExpenses.fold(
      0.0,
      (sum, expense) => sum + (expense.amount ?? 0),
    );

    final difference = currentTotal - previousTotal;
    final percentageChange = previousTotal > 0
        ? ((difference / previousTotal) * 100)
        : (currentTotal > 0 ? 100.0 : 0.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildComparisonHeader(
          context,
          currentTotal,
          previousTotal,
          difference,
          percentageChange,
        ),
        SizedBox(height: 16.h),
        _buildComparisonChart(context, currentTotal, previousTotal),
        SizedBox(height: 16.h),
        _buildCategoryComparison(context),
      ],
    );
  }

  Widget _buildComparisonHeader(
    BuildContext context,
    double currentTotal,
    double previousTotal,
    double difference,
    double percentageChange,
  ) {
    final isIncrease = difference > 0;
    final isDecrease = difference < 0;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isIncrease
              ? [Colors.red[50]!, Colors.red[100]!]
              : isDecrease
              ? [Colors.green[50]!, Colors.green[100]!]
              : [Colors.grey[50]!, Colors.grey[100]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isIncrease
              ? Colors.red[200]!
              : isDecrease
              ? Colors.green[200]!
              : Colors.grey[300]!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isIncrease
                    ? Icons.trending_up
                    : isDecrease
                    ? Icons.trending_down
                    : Icons.trending_flat,
                color: isIncrease
                    ? Colors.red[700]
                    : isDecrease
                    ? Colors.green[700]
                    : Colors.grey[700],
                size: 28.sp,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isIncrease
                          ? 'Chi tiêu tăng'
                          : isDecrease
                          ? 'Chi tiêu giảm'
                          : 'Chi tiêu không đổi',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: isIncrease
                            ? Colors.red[700]
                            : isDecrease
                            ? Colors.green[700]
                            : Colors.grey[700],
                      ),
                    ),
                    Text(
                      'So với tháng trước',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${isIncrease ? '+' : ''}${percentageChange.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                      color: isIncrease
                          ? Colors.red[700]
                          : isDecrease
                          ? Colors.green[700]
                          : Colors.grey[700],
                    ),
                  ),
                  Text(
                    CurrencyFormatter.formatCurrency(difference.abs()),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(color: Colors.grey[400]),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMonthStat('Tháng trước', previousTotal, Colors.blue[600]!),
              Container(width: 1, height: 40.h, color: Colors.grey[300]),
              _buildMonthStat('Tháng này', currentTotal, Colors.orange[600]!),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMonthStat(String label, double amount, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          CurrencyFormatter.formatCurrency(amount),
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildComparisonChart(
    BuildContext context,
    double currentTotal,
    double previousTotal,
  ) {
    final maxY = [currentTotal, previousTotal].reduce((a, b) => a > b ? a : b);

    return SizedBox(
      height: 200.h,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceEvenly,
          maxY: maxY * 1.2,
          minY: 0,
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (group) => Colors.black87,
              tooltipPadding: EdgeInsets.all(8.w),
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final isCurrentMonth = groupIndex == 1;
                return BarTooltipItem(
                  isCurrentMonth ? 'Tháng này\n' : 'Tháng trước\n',
                  TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12.sp,
                  ),
                  children: [
                    TextSpan(
                      text: CurrencyFormatter.formatCurrency(rod.toY),
                      style: TextStyle(
                        color: Colors.yellow[300],
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  switch (value.toInt()) {
                    case 0:
                      return Padding(
                        padding: EdgeInsets.only(top: 8.h),
                        child: Text(
                          'Tháng trước',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.blue[700],
                          ),
                        ),
                      );
                    case 1:
                      return Padding(
                        padding: EdgeInsets.only(top: 8.h),
                        child: Text(
                          'Tháng này',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.orange[700],
                          ),
                        ),
                      );
                    default:
                      return const SizedBox();
                  }
                },
                reservedSize: 32.h,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 50.w,
                getTitlesWidget: (value, meta) {
                  return Text(
                    _formatYAxisValue(value),
                    style: TextStyle(fontSize: 10.sp, color: Colors.grey[600]),
                  );
                },
              ),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY / 5,
            getDrawingHorizontalLine: (value) {
              return FlLine(color: Colors.grey[300], strokeWidth: 1);
            },
          ),
          borderData: FlBorderData(show: false),
          barGroups: [
            BarChartGroupData(
              x: 0,
              barRods: [
                BarChartRodData(
                  toY: previousTotal,
                  color: Colors.blue[400],
                  width: 60.w,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(6.r),
                  ),
                ),
              ],
            ),
            BarChartGroupData(
              x: 1,
              barRods: [
                BarChartRodData(
                  toY: currentTotal,
                  color: Colors.orange[400],
                  width: 60.w,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(6.r),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryComparison(BuildContext context) {
    final currentCategories = <String, double>{};
    for (final expense in currentMonthExpenses) {
      final category = expense.categoryName ?? 'Khác';
      currentCategories[category] =
          (currentCategories[category] ?? 0) + (expense.amount ?? 0);
    }

    final previousCategories = <String, double>{};
    for (final expense in previousMonthExpenses) {
      final category = expense.categoryName ?? 'Khác';
      previousCategories[category] =
          (previousCategories[category] ?? 0) + (expense.amount ?? 0);
    }

    final allCategories =
        {...currentCategories.keys, ...previousCategories.keys}.toList()
          ..sort((a, b) {
            final currentA = currentCategories[a] ?? 0;
            final currentB = currentCategories[b] ?? 0;
            return currentB.compareTo(currentA);
          });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'So sánh theo danh mục',
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12.h),
        ...allCategories.take(5).map((category) {
          final currentAmount = currentCategories[category] ?? 0;
          final previousAmount = previousCategories[category] ?? 0;
          final difference = currentAmount - previousAmount;
          final isIncrease = difference > 0;

          return Container(
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        category,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      isIncrease ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 16.sp,
                      color: isIncrease ? Colors.red[600] : Colors.green[600],
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      CurrencyFormatter.formatCurrency(difference.abs()),
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        color: isIncrease ? Colors.red[600] : Colors.green[600],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tháng trước',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            CurrencyFormatter.formatCurrency(previousAmount),
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward, size: 16.sp, color: Colors.grey),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Tháng này',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            CurrencyFormatter.formatCurrency(currentAmount),
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.orange[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  String _formatYAxisValue(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}K';
    }
    return value.toStringAsFixed(0);
  }
}
