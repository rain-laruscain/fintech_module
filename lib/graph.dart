import 'package:fintech_module/transactions.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

Widget buildchart({required List<ProfitPoint> chartdata}) {
  DateTime now = DateTime.now();
  return SfCartesianChart(
    primaryXAxis: DateTimeAxis(),
    primaryYAxis: NumericAxis(),
    legend: Legend(isVisible: true),
    series: <LineSeries<ProfitPoint, DateTime>>[
      LineSeries<ProfitPoint, DateTime>(
        name: 'Gross Profit',
        dataSource: chartdata,
        xValueMapper: (ProfitPoint datum, _) => datum.date,
        yValueMapper: (ProfitPoint datum, _) => datum.grossProfit,
        markerSettings: const MarkerSettings(isVisible: true),
      ),
      LineSeries<ProfitPoint, DateTime>(
        name: 'Net Profit',
        dataSource: chartdata,
        xValueMapper: (ProfitPoint datum, _) => datum.date,
        yValueMapper: (ProfitPoint datum, _) => datum.netProfit,
        markerSettings: const MarkerSettings(isVisible: true),
      ),
    ],
  );
}