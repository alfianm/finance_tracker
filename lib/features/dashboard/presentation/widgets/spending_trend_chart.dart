import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../transactions/domain/transaction.dart';

class SpendingTrendChart extends StatelessWidget {
  final List<Transaction> transactions;

  const SpendingTrendChart({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    final textColor = context.appPrimaryTextColor;
    final mutedColor = context.appHintTextColor;
    final spots = _buildSpots();
    final maxSpotY = spots.isEmpty
        ? 0.0
        : spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    final maxY = maxSpotY == 0 ? 100.0 : maxSpotY * 1.3;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.appSurfaceColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.appBorderColor),
        boxShadow: context.appSoftShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Spending Trend',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '7 days overview',
            style: TextStyle(fontSize: 12, color: mutedColor),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 160,
            child: spots.isEmpty
                ? Center(
                    child: Text(
                      'No expense data yet',
                      style: TextStyle(color: mutedColor, fontSize: 13),
                    ),
                  )
                : LineChart(
                    LineChartData(
                      minY: 0,
                      maxY: maxY,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: maxY / 4,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: context.appGridLineColor,
                          strokeWidth: 1,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            interval: 1,
                            getTitlesWidget: (value, meta) {
                              final day = DateTime.now().subtract(
                                Duration(days: 6 - value.toInt()),
                              );
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  DateFormat('E').format(day).substring(0, 2),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: mutedColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          curveSmoothness: 0.3,
                          color: const Color(0xFFFF3366),
                          barWidth: 3,
                          isStrokeCapRound: true,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (spot, percent, barData, index) {
                              return FlDotCirclePainter(
                                radius: 4,
                                color: context.appSurfaceColor,
                                strokeWidth: 2.5,
                                strokeColor: const Color(0xFFFF3366),
                              );
                            },
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFFFF3366).withValues(alpha: 0.15),
                                const Color(0xFFFF3366).withValues(alpha: 0.0),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ],
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipItems: (touchedSpots) {
                            return touchedSpots.map((s) {
                              final formatted = NumberFormat.currency(
                                locale: 'id_ID',
                                symbol: 'Rp ',
                                decimalDigits: 0,
                              ).format(s.y);
                              return LineTooltipItem(
                                formatted,
                                const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              );
                            }).toList();
                          },
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  List<FlSpot> _buildSpots() {
    final now = DateTime.now();
    final Map<int, double> dailyExpense = {};

    // Initialize last 7 days with 0
    for (int i = 0; i < 7; i++) {
      dailyExpense[i] = 0;
    }

    for (var t in transactions) {
      if (t.type != TransactionType.expense) continue;
      final diff = DateTime(
        now.year,
        now.month,
        now.day,
      ).difference(DateTime(t.date.year, t.date.month, t.date.day)).inDays;
      if (diff >= 0 && diff < 7) {
        final index = 6 - diff; // 0 = oldest, 6 = today
        dailyExpense[index] = (dailyExpense[index] ?? 0) + t.amount;
      }
    }

    return dailyExpense.entries
        .map((e) => FlSpot(e.key.toDouble(), e.value))
        .toList();
  }
}
