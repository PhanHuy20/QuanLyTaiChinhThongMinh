import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../data/models/expense_model.dart';
import '../../../core/utils/currency_formatter.dart';

class InteractiveBarChart extends StatefulWidget {
  final List<ExpenseModel> expenses;
  final String period;

  const InteractiveBarChart({
    super.key,
    required this.expenses,
    required this.period,
  });

  @override
  State<InteractiveBarChart> createState() => _InteractiveBarChartState();
}

class _InteractiveBarChartState extends State<InteractiveBarChart> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final chartData = _prepareChartData();

    if (chartData.isEmpty) {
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

    return Column(
      children: [
        SizedBox(
          height: 250.h,
          child: Padding(
            padding: EdgeInsets.only(right: 16.w, top: 16.h),
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: _getMaxY(chartData),
                minY: 0,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (group) => Colors.black87,
                    tooltipPadding: EdgeInsets.all(8.w),
                    tooltipMargin: 8.h,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final data = chartData[groupIndex];
                      return BarTooltipItem(
                        '${data['label']}\n',
                        TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12.sp,
                        ),
                        children: [
                          TextSpan(
                            text: CurrencyFormatter.formatCurrency(
                              data['amount'],
                            ),
                            style: TextStyle(
                              color: Colors.yellow[300],
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextSpan(
                            text: '\n${data['count']} giao dịch',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11.sp,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  touchCallback: (FlTouchEvent event, barTouchResponse) {
                    setState(() {
                      if (!event.isInterestedForInteractions ||
                          barTouchResponse == null ||
                          barTouchResponse.spot == null) {
                        _touchedIndex = -1;
                        return;
                      }
                      _touchedIndex =
                          barTouchResponse.spot!.touchedBarGroupIndex;
                    });
                  },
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
                        if (value.toInt() >= chartData.length) {
                          return const SizedBox();
                        }
                        return Padding(
                          padding: EdgeInsets.only(top: 8.h),
                          child: Text(
                            chartData[value.toInt()]['label'],
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey[700],
                            ),
                          ),
                        );
                      },
                      reservedSize: 32.h,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 50.w,
                      getTitlesWidget: (value, meta) {
                        if (value == 0) {
                          return Text(
                            '0',
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: Colors.grey[600],
                            ),
                          );
                        }
                        return Text(
                          _formatYAxisValue(value),
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: Colors.grey[600],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: _getMaxY(chartData) / 5,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(color: Colors.grey[300], strokeWidth: 1);
                  },
                ),
                borderData: FlBorderData(show: false),
                barGroups: chartData.asMap().entries.map((entry) {
                  final index = entry.key;
                  final data = entry.value;
                  final isTouched = index == _touchedIndex;

                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: data['amount'],
                        color: isTouched
                            ? Theme.of(context).primaryColor
                            : Theme.of(
                                context,
                              ).primaryColor.withValues(alpha: 0.7),
                        width: isTouched ? 22.w : 18.w,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(4.r),
                        ),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: _getMaxY(chartData),
                          color: Colors.grey[200],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ),
        if (_touchedIndex >= 0 && _touchedIndex < chartData.length)
          _buildDetailSection(chartData[_touchedIndex]),
      ],
    );
  }

  Widget _buildDetailSection(Map<String, dynamic> data) {
    final expenses = data['expenses'] as List<ExpenseModel>;

    return Container(
      margin: EdgeInsets.only(top: 16.h),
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 20.sp,
                    color: Theme.of(context).primaryColor,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    _getDetailTitle(data['label']),
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ],
              ),
              Text(
                CurrencyFormatter.formatCurrency(data['amount']),
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.red[600],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ...expenses.take(3).map((expense) {
            return Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Row(
                children: [
                  Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: BoxDecoration(
                      color: Color(
                        expense.categoryColor ?? Colors.grey.toARGB32(),
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      expense.categoryName ?? 'Không có danh mục',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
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
          if (expenses.length > 3)
            Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Text(
                '+ ${expenses.length - 3} giao dịch khác',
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

  List<Map<String, dynamic>> _prepareChartData() {
    if (widget.expenses.isEmpty) return [];

    Map<String, List<ExpenseModel>> groupedExpenses = {};

    for (final expense in widget.expenses) {
      final date = expense.date ?? DateTime.now();
      String key;

      switch (widget.period) {
        case 'week':
          final weekDay = date.weekday;
          final dayNames = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];
          key = dayNames[weekDay % 7];
          break;
        case 'month':
          key = '${date.day}/${date.month}';
          break;
        case 'year':
          key = 'T${date.month}';
          break;
        default:
          key = '${date.day}/${date.month}';
      }

      groupedExpenses[key] = groupedExpenses[key] ?? [];
      groupedExpenses[key]!.add(expense);
    }

    List<Map<String, dynamic>> chartData = [];

    List<String> sortedKeys = groupedExpenses.keys.toList();

    if (widget.period == 'month') {
      sortedKeys.sort((a, b) {
        final dayA = int.tryParse(a.split('/')[0]) ?? 0;
        final dayB = int.tryParse(b.split('/')[0]) ?? 0;
        return dayA.compareTo(dayB);
      });
    } else if (widget.period == 'week') {
      final dayOrder = {
        'T2': 1,
        'T3': 2,
        'T4': 3,
        'T5': 4,
        'T6': 5,
        'T7': 6,
        'CN': 7,
      };
      sortedKeys.sort((a, b) {
        final orderA = dayOrder[a] ?? 0;
        final orderB = dayOrder[b] ?? 0;
        return orderA.compareTo(orderB);
      });
    } else if (widget.period == 'year') {
      sortedKeys.sort((a, b) {
        final monthA = int.tryParse(a.substring(1)) ?? 0;
        final monthB = int.tryParse(b.substring(1)) ?? 0;
        return monthA.compareTo(monthB);
      });
    }

    int maxBars = widget.period == 'week'
        ? 7
        : widget.period == 'month'
        ? 31
        : 12;

    if (widget.period == 'month' && sortedKeys.length > 10) {
      sortedKeys = sortedKeys.skip(sortedKeys.length - 10).toList();
    }

    for (final key in sortedKeys.take(maxBars)) {
      final expenses = groupedExpenses[key]!;
      final totalAmount = expenses.fold(
        0.0,
        (sum, expense) => sum + (expense.amount ?? 0),
      );

      chartData.add({
        'label': key,
        'amount': totalAmount,
        'count': expenses.length,
        'expenses': expenses,
      });
    }

    return chartData;
  }

  double _getMaxY(List<Map<String, dynamic>> chartData) {
    if (chartData.isEmpty) return 100;

    double max = chartData
        .map((data) => data['amount'] as double)
        .reduce((a, b) => a > b ? a : b);

    return max * 1.2;
  }

  String _formatYAxisValue(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}K';
    }
    return value.toStringAsFixed(0);
  }

  String _getDetailTitle(String label) {
    if (widget.period == 'month') {
      return 'Chi tiết ngày $label';
    } else if (widget.period == 'week') {
      final dayNames = {
        'T2': 'thứ 2',
        'T3': 'thứ 3',
        'T4': 'thứ 4',
        'T5': 'thứ 5',
        'T6': 'thứ 6',
        'T7': 'thứ 7',
        'CN': 'chủ nhật',
      };
      return 'Chi tiết ${dayNames[label] ?? label}';
    } else if (widget.period == 'year') {
      return 'Chi tiết tháng ${label.substring(1)}';
    }
    return 'Chi tiết $label';
  }
}
