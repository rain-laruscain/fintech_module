import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'editor.dart';
import 'transactions.dart';

Summary? sum_today;
void main() async {
  String date_today = Summary.getDateToday();
  // checks if incomplete summary for today currently exists
  sum_today = (Summary.summaryExists(date_today))
      ? Summary.searchSummary(date_today)
      : Summary.createToday();

  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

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
                      Placeholder(
                        fallbackHeight: windowHeight! * 0.3,
                        fallbackWidth: windowWidth! * 0.2,
                      ),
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
