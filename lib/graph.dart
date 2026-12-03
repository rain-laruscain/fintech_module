import 'package:fintech_module/transactions.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import 'graphrange.dart';

Widget buildchart({
  required List<ProfitSeries> chartSeries,
  required Ranges range,
}) {
  DateTime now = DateTime.now();
  final cutoff = switch (range) {
    Ranges.day => now.subtract(const Duration(hours: 24)),
    Ranges.three => now.subtract(const Duration(hours: 72)),
    Ranges.week => now.subtract(const Duration(days: 7)),
    Ranges.month => now.subtract(const Duration(days: 30)),
    Ranges.year => now.subtract(const Duration(days: 365)),
    Ranges.all => null,
  };

  final visibleSeries = chartSeries
      .map(
        (line) => ProfitSeries(
          name: line.name,
          points: line.points
              .where(
                (point) => cutoff == null || !point.datetime.isBefore(cutoff),
              )
              .toList(),
        ),
      )
      .where((line) => line.points.isNotEmpty)
      .toList();

  return SfCartesianChart(
    primaryXAxis: DateTimeAxis(),
    primaryYAxis: NumericAxis(),
    legend: Legend(isVisible: visibleSeries.length > 1),
    series: visibleSeries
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
