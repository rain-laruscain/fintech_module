import 'package:flutter/material.dart';
import 'transactions.dart';
import 'graph.dart';

Summary? sum_today;
void main() {  
  String date_today = Summary.getDateToday();
  // checks if incomplete summary for today currently exists
  sum_today = (Summary.summaryExists(date_today)) ? Summary.searchSummary(date_today): Summary.createToday();

  runApp(
    MaterialApp(
    routes: {
      '/': (context) => const HomePage(),
      '/details': (context) => const SecondPage(),
    }
    )
  );
}

void addEntry() {
  error = '';
  try {
    price = double.parse(_getText3.text.toString());
  }
  catch(e) {
    error = 'This is not a price tag.';
    return;
  }
  Transaction _t = Transaction.create(price);
  sum_today!.addTransaction(_t);
}

void editEntry() {
  error = '';
  try {
    price = double.parse(_getText3.text.toString());
    id=_getText1.text;
  }
  catch(e) {
    error = 'This is not a price tag.';
    return;
  }
  Transaction.editTrans(id, price);
  // update transaction object in current summary object
  sum_today!.recalculate();
  // end update
  if (!Transaction.trans_complete) {
    error = 'ID not found.';
    }
  else {
    error = 'Updated!';
  }
}

void deleteEntry() {
  id=_getText1.text;
  Transaction.deleteTrans(id);
  sum_today!.deleteTransaction(id);
    if (!Transaction.trans_complete) {
    error = 'ID not found.';
    }
  else {
    error = 'Deleted!';
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

double? windowWidth = 1280;
double? windowHeight = 800;
bool display_transactions = true;
bool numCheck = false;
String error = '';
String id = '';
double price = 0;
final _getText1 = TextEditingController();
  //final _getText2 = TextEditingController();
final _getText3 = TextEditingController();

class _HomePageState extends State<HomePage> {

  void errorSet() {
  setState(() {
   error = error;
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
      appBar: AppBar(title: const Text('Home Screen'),),
      body: DecoratedBox(
        decoration:BoxDecoration(
          image: DecorationImage(
            image: AssetImage('web/images/fihh.jpg'),
            fit: BoxFit.fill,
          ),
        ),
        child: Center(
          child: Container(
              height: windowHeight, width: windowWidth,
              decoration: BoxDecoration(
              color: Colors.white, 
              border: Border.all(width: 2, color: Colors.black)
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [  

                //left part
                Container(
                  height: windowHeight! * 0.8, width: windowWidth! * 0.5,
                  decoration: BoxDecoration(
                  color: Colors.white, 
                  ),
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
                        margin: EdgeInsetsGeometry.all(10),
                        child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Switch(
                            value: display_transactions,
                            onChanged: (bool value) {
                              setState(() {
                                display_transactions = value;
                              });
                            },
                          ),
                          Container(
                            margin: EdgeInsets.only(left: 10),
                            child: Text(display_transactions ? 'Transactions Table' : 'Summary Table',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ),
                          
                        ])
                      ),
                      SizedBox(
                        height: windowHeight! * 0.4,
                        width: windowWidth! * 0.5,
                        child: display_transactions ? transaction_table() : summary_table,
                      ),
                    ],
                  ),
                ),

                //right part
                Container(
                  height: windowHeight! * 0.9, width: windowWidth! * 0.4,
                  decoration: BoxDecoration(
                  color: Colors.white, 
                  border: Border.all(width: 2, color: Colors.black)
                  ),
                  child: Padding(
                    padding: EdgeInsetsGeometry.all(15),
                    child: Column(
                    mainAxisAlignment: .spaceEvenly,
                    crossAxisAlignment: .center,
                    children: [

                    Text('Insert Price:', style: TextStyle(color: Colors.black),),
                    SizedBox(
                      width: 120,
                      height: 60,
                      child: TextField(
                      controller: _getText3,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      maxLength: 8
                    )),

                    ElevatedButton(
                      onPressed:(){
                        addEntry();
                        errorSet();
                      }, child: const Text('Add Entry')
                    ),

                    Text('Insert ID:',style: TextStyle(color: Colors.black),),
                    SizedBox(
                      width: 90,
                      height: 60,
                      child: TextField(
                      controller: _getText1,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      maxLength: 4
                    )),

                    Row(
                      mainAxisAlignment: .spaceEvenly,
                      children: [
                      ElevatedButton(
                        onPressed:(){
                          editEntry();
                          errorSet();
                        }, child: const Text('Edit Entry')
                      ),
                      ElevatedButton(
                        onPressed:(){
                          deleteEntry();
                          errorSet();
                        }, child: const Text('Delete Entry')
                      ),

                    ],),

                    Text('$error',style: TextStyle(color: Colors.red),),

                    ElevatedButton(
                      onPressed:(){
                        Navigator.pushNamed(
                          context, '/details'
                        );
                      }, child: const Text('Calculate Net Profit')
                    ), 
                  ],
                  )
                  )
                )
                ]  
              ),
        ),
        
       ),
      ),
    );
  }
}

class SecondPage extends StatelessWidget {
  const SecondPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Results'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
          }, child: const Text('Go Back'))
      ),
    );
  }
}