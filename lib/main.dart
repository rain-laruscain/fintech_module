import 'package:fintech_module/graphrange.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firestore_service.dart';
import 'firebase_options.dart';
import 'editor.dart';
import 'transactions.dart';
import 'graph.dart';

Summary? sum_today;
void main() async {
  // connect to firebase
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // load all existing entries from summaries into global transactions
  await FirestoreService.loadAllTransAndSums();

  // checks if incomplete summary for today currently exists
  String date_today = Summary.getDateToday();
  sum_today = (Summary.summaryExists(date_today))
      ? Summary.searchSummary(date_today)
      : Summary.createToday();

  runApp(MaterialApp(routes: {'/': (context) => const HomePage()}));
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

double? windowWidth = 1200;
double? windowHeight = 800;

class _HomePageState extends State<HomePage> {
  bool _displayTransactions = true;

  Ranges _selectScope = Ranges.day;
  int _tableRevision = 0;

  void _dataChanged() {
    setState(() {
      _tableRevision++;
    });
  }

  @override
  Widget build(BuildContext context) {
    //Data functionality for the chart
    final chartTransactionData =
        Transaction.global_transactions
            .whereType<Transaction>()
            .map(
              (transaction) => ProfitPoint(
                datetime: Transaction.dateTimeFormat.parseStrict(
                  transaction.trans_datetime,
                ),
                dataPoint: transaction.trans_price,
              ),
            )
            .toList()
          ..sort((a, b) => a.datetime.compareTo(b.datetime));

    final dailySummaryData =
        Summary.global_summaries
            .whereType<Summary>()
            .map(
              (summary) => (
                datetime: Summary.dateFormat.parseStrict(summary.sum_date),
                grossProfit: summary.sum_gross_profit,
                netProfit: summary.sum_net_profit,
              ),
            )
            .toList()
          ..sort((a, b) => a.datetime.compareTo(b.datetime));

    final chartSeries = <ProfitSeries>[
      if (_selectScope == Ranges.day || _selectScope == Ranges.three)
        ProfitSeries(name: 'Sales', points: chartTransactionData),
      if (_selectScope != Ranges.day)
        ProfitSeries(
          name: 'Gross Profit',
          points: dailySummaryData
              .map(
                (summary) => ProfitPoint(
                  datetime: summary.datetime,
                  dataPoint: summary.grossProfit,
                ),
              )
              .toList(),
        ),
      if (_selectScope != Ranges.day)
        ProfitSeries(
          name: 'Net Profit',
          points: dailySummaryData
              .map(
                (summary) => ProfitPoint(
                  datetime: summary.datetime,
                  dataPoint: summary.netProfit,
                ),
              )
              .toList(),
        ),
    ];

    // Widget Result
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Screen', style: TextStyle(fontSize: 10)),
        toolbarHeight: 15,
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('web/images/fihh.jpg'),
            fit: BoxFit.fill,
          ),
        ),
        child: Center(
          child: Container(
            height: windowHeight,
            width: windowWidth,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(width: 2, color: Colors.black),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                //left part
                Container(
                  height: windowHeight! * 0.8,
                  width: windowWidth! * 0.5,
                  decoration: BoxDecoration(color: Colors.white),
                  child: Column(
                    children: [
                      // graph
                      SizedBox(
                        width: windowWidth! * 0.5,
                        height: windowHeight! * 0.3,
                        child: buildchart(
                          chartSeries: chartSeries,
                          range: _selectScope,
                        ),
                      ),
                      // table and graph options
                      Container(
                        margin: const EdgeInsets.all(3),
                        child: Row(
                          children: [
                            Transform.scale(
                              scale: 0.6,
                              child: Switch(
                                value: _displayTransactions,
                                onChanged: (bool value) {
                                  setState(() {
                                    _displayTransactions = value;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _displayTransactions
                                  ? 'Transactions Table'
                                  : 'Summary Table',
                              style: const TextStyle(fontSize: 15),
                            ),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: SegmentedButton<Ranges>(
                                    showSelectedIcon: false,
                                    style: ButtonStyle(
                                      enableFeedback: false,
                                      visualDensity: VisualDensity.compact,
                                      padding:
                                          const WidgetStatePropertyAll<
                                            EdgeInsetsGeometry
                                          >(
                                            EdgeInsets.symmetric(horizontal: 8),
                                          ),
                                      backgroundColor:
                                          WidgetStateProperty.resolveWith<
                                            Color?
                                          >(
                                            (states) =>
                                                states.contains(
                                                  WidgetState.selected,
                                                )
                                                ? Colors.black12
                                                : null,
                                          ),
                                    ),
                                    segments: const [
                                      ButtonSegment<Ranges>(
                                        value: Ranges.day,
                                        label: Text("Day"),
                                      ),
                                      ButtonSegment<Ranges>(
                                        value: Ranges.three,
                                        label: Text("3 Days"),
                                      ),
                                      ButtonSegment<Ranges>(
                                        value: Ranges.week,
                                        label: Text("Week"),
                                      ),
                                      ButtonSegment<Ranges>(
                                        value: Ranges.month,
                                        label: Text("Month"),
                                      ),
                                      ButtonSegment<Ranges>(
                                        value: Ranges.year,
                                        label: Text("Year"),
                                      ),
                                      ButtonSegment<Ranges>(
                                        value: Ranges.all,
                                        label: Text("All"),
                                      ),
                                    ],
                                    selected: {_selectScope},
                                    onSelectionChanged: (selection) {
                                      setState(
                                        () => _selectScope = selection.first,
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: windowHeight! * 0.4,
                        width: windowWidth! * 0.5,
                        child: _displayTransactions
                            ? transaction_table()
                            : summary_table(),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: (windowWidth! * 0.05)),
                //right part
                RightMenu(
                  height: windowHeight! * 0.81,
                  width: windowWidth! * 0.3,
                  showTransactionEditor: _displayTransactions,
                  onDataChanged: _dataChanged,
                  summary: sum_today!,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RightMenu extends StatelessWidget {
  const RightMenu({
    super.key,
    required this.height,
    required this.width,
    required this.showTransactionEditor,
    required this.onDataChanged,
    required this.summary,
  });

  final double height;
  final double width;
  final VoidCallback onDataChanged;
  final Summary summary;
  final bool showTransactionEditor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(width: 2, color: Colors.black),
      ),
      child: Padding(
        padding: EdgeInsetsGeometry.all(15),
        child: Column(
          children: [
            Expanded(
              child: (showTransactionEditor)
                  ? TransactionEditor(
                      summary: summary,
                      onDataChanged: onDataChanged,
                    )
                  : SummaryEditor(
                      summary: summary,
                      onDataChanged: onDataChanged,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
