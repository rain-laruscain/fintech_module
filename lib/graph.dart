import 'package:fintech_module/transactions.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

Widget buildchart({required List<ProfitPoint> chartdata}) {
  return SfCartesianChart(
    primaryXAxis: DateTimeAxis(
    ),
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

/*
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: SfCartesianChart(
        primaryXAxis: CategoryAxis(),
            // Chart title
            title: ChartTitle(text: 'Half yearly sales analysis'),
            // Enable legend
            legend: Legend(isVisible: true),
        primaryYAxis: NumericAxis(),
        series: <LineSeries<SalesData, String>>[
          LineSeries<SalesData, String>(
            dataSource: [
              SalesData('Mon', 15),
              SalesData('Tue', 12),
              SalesData('Wed', 11),
              SalesData('Thu', 9),
              SalesData('Fri', 16),
              SalesData('Sat', 22),
              SalesData('Sun', 34),
            ],
            xValueMapper: (SalesData sales, _) => sales.year,
            yValueMapper: (SalesData sales, _) => sales.sales,

            dataLabelSettings: DataLabelSettings(isVisible: true),
          )
        ]
      ),
    );
  }
}

class SalesData {
  SalesData(this.year, this.sales);
  final String year;
  final double sales;
}*/
