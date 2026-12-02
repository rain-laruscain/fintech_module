import 'package:fintech_module/transactions.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import 'graphrange.dart';

Widget buildchart({required List<ProfitSeries> chartSeries, required Ranges range }) {

  DateTime now = DateTime.now();
  final cutoff = switch (range) {
    Ranges.day    => now.subtract(const Duration(hours: 24)),
    Ranges.three  => now.subtract(const Duration(hours: 72)),
    Ranges.week   => now.subtract(const Duration(days: 7)),
    Ranges.month  => now.subtract(const Duration(days: 30)),
    Ranges.year   => now.subtract(const Duration(days: 365)),
    Ranges.all    => null,
  };

  // TODO: Implement range filtering.
  
  return SfCartesianChart(
    primaryXAxis: DateTimeAxis(),
    primaryYAxis: NumericAxis(),
    legend: Legend(isVisible: chartSeries.length > 1),
    series: chartSeries
        .map<LineSeries<ProfitPoint, DateTime>>(
          (line) => LineSeries<ProfitPoint, DateTime>(
            name: line.name,
            dataSource: line.points,
            xValueMapper: (point, _) => point.datetime,
            yValueMapper: (point, _) => point.dataPoint,
            markerSettings: const MarkerSettings(isVisible: true),
          ),
        )
        .toList(),
  );
}