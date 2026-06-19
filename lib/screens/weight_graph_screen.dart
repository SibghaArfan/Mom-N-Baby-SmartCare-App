import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class WeightGraphScreen extends StatelessWidget {
  const WeightGraphScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Weekly Weight Graph"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: LineChart(
          LineChartData(
            gridData: FlGridData(show: true),
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    switch (value.toInt()) {
                      case 0:
                        return const Text('Mon');
                      case 1:
                        return const Text('Tue');
                      case 2:
                        return const Text('Wed');
                      case 3:
                        return const Text('Thu');
                      case 4:
                        return const Text('Fri');
                      case 5:
                        return const Text('Sat');
                      case 6:
                        return const Text('Sun');
                    }
                    return const Text('');
                  },
                ),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                isCurved: true,
                color: Colors.pink,
                spots: const [
                  FlSpot(0, 55),
                  FlSpot(1, 55.2),
                  FlSpot(2, 55.5),
                  FlSpot(3, 56),
                  FlSpot(4, 55.8),
                  FlSpot(5, 56.1),
                  FlSpot(6, 56.3),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
