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
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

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
  int _tableRevision = 0;

  void _dataChanged() {
    setState(() {
      _tableRevision++;
    });
  }

  @override
  Widget build(BuildContext context) {
    
    final chartData = Summary.global_summaries
    .whereType<Summary>()
    .map((summary) => ProfitPoint(
          date: Summary.dateFormat.parseStrict(summary.sum_date),
          grossProfit: summary.sum_gross_profit,
          netProfit: summary.sum_net_profit,
        ))
    .toList()
  ..sort((a, b) => a.date.compareTo(b.date));

debugPrint(
  'Chart dates: ${chartData.map((point) => point.date.toIso8601String()).join(', ')}',
);
debugPrint('Summary count: ${Summary.global_summaries.length}');
debugPrint('Chart dates: ${chartData.map((point) => point.date).toSet()}');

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
                        child: buildchart(chartdata: chartData
                        // Fake ProfitPoint to test
                        /*
                          [
                            ProfitPoint(date: DateTime(2017, 5, 10), grossProfit: 15, netProfit: 7),
                            ProfitPoint(date: DateTime(2017, 5, 11), grossProfit: 13, netProfit: 8),
                            ProfitPoint(date: DateTime(2017, 5, 12), grossProfit: 11, netProfit: 9),
                            ProfitPoint(date: DateTime(2017, 5, 13), grossProfit: 17, netProfit: 10),
                            ProfitPoint(date: DateTime(2017, 5, 14), grossProfit: 14, netProfit: 12),
                            ProfitPoint(date: DateTime(2017, 5, 15), grossProfit: 19, netProfit: 16),
                            ProfitPoint(date: DateTime(2017, 5, 16), grossProfit: 25, netProfit: 13),
                          ]
                        */
                        )),
                      // table and graph options
                      Container(
                        margin: EdgeInsetsGeometry.all(3),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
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
                            Container(
                              margin: EdgeInsets.only(left: 10),
                              child: Text(
                                _displayTransactions
                                    ? 'Transactions Table'
                                    : 'Summary Table',
                                style: TextStyle(fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: windowHeight! * 0.4,
                        width: windowWidth! * 0.5,
                        child: _displayTransactions ? transaction_table() : summary_table()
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
