import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/bloc/analytics/analytics_bloc.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/formatters.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _months = 6;
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: BlocBuilder<AnalyticsBloc, AnalyticsState>(
        builder: (context, state) {
          final isLoading = state.status == AnalyticsStatus.loading;
          return Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 6, label: Text('6 months')),
                    ButtonSegment(value: 12, label: Text('12 months')),
                  ],
                  selected: {_months},
                  onSelectionChanged: (s) {
                    setState(() => _months = s.first);
                    context.read<AnalyticsBloc>().add(AnalyticsLoadRequested(months: _months));
                  },
                ),
                const SizedBox(height: 12),
                if (isLoading)
                  const Expanded(child: Center(child: CircularProgressIndicator()))
                else if (state.points.isEmpty)
                  const Expanded(child: Center(child: Text('No data')))
                else ...[
                  Expanded(
                    child: BarChart(
                      BarChartData(
                        barTouchData: BarTouchData(
                          enabled: true,
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              final p = state.points[group.x.toInt()];
                              final month = DateUtilsX.formatMonth(p.month);
                              final label = rodIndex == 0 ? 'Income' : 'Expense';
                              return BarTooltipItem('$month\n$label: ${formatCurrency(rod.toY)}', const TextStyle(color: Colors.white));
                            },
                          ),
                          touchCallback: (evt, resp) {
                            setState(() {
                              _selectedIndex = resp?.spot?.touchedBarGroupIndex;
                            });
                          },
                        ),
                        barGroups: [
                          for (int i = 0; i < state.points.length; i++)
                            BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(toY: state.points[i].income, color: Colors.green, width: 9, borderRadius: BorderRadius.circular(2)),
                                BarChartRodData(toY: state.points[i].expense, color: Colors.red, width: 9, borderRadius: BorderRadius.circular(2)),
                              ],
                              barsSpace: 8,
                            ),
                        ],
                        gridData: const FlGridData(show: true, drawVerticalLine: false),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 44,
                              getTitlesWidget: (value, meta) => Text(formatCompact(value), style: const TextStyle(fontSize: 10)),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final idx = value.toInt();
                                if (idx < 0 || idx >= state.points.length) return const SizedBox.shrink();
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Text(DateUtilsX.formatMonth(state.points[idx].month), style: const TextStyle(fontSize: 10)),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                      swapAnimationDuration: const Duration(milliseconds: 250),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_selectedIndex != null)
                    _MonthDetailCard(
                      month: DateUtilsX.formatMonth(state.points[_selectedIndex!].month),
                      income: state.points[_selectedIndex!].income,
                      expense: state.points[_selectedIndex!].expense,
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      _Legend(color: Colors.green, text: 'Income'),
                      SizedBox(width: 16),
                      _Legend(color: Colors.red, text: 'Expense'),
                    ],
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String text;
  const _Legend({required this.color, required this.text});
  @override
  Widget build(BuildContext context) => Row(children: [Container(width: 12, height: 12, color: color), const SizedBox(width: 6), Text(text)]);
}

class _MonthDetailCard extends StatelessWidget {
  final String month;
  final double income;
  final double expense;
  const _MonthDetailCard({required this.month, required this.income, required this.expense});

  @override
  Widget build(BuildContext context) {
    final balance = income - expense;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(month, style: Theme.of(context).textTheme.titleMedium),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Income: ${formatCurrency(income)}', style: TextStyle(color: Colors.green.shade700)),
                Text('Expense: ${formatCurrency(expense)}', style: TextStyle(color: Colors.red.shade700)),
                Text('Balance: ${formatCurrency(balance)}', style: TextStyle(color: balance >= 0 ? Colors.teal : Colors.red.shade700, fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
