import 'package:flutter/material.dart';
import 'transactions.dart';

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
  priceCheck();
  if (num_validated) {
  Transaction _t = Transaction.create(price);
  sum_today!.addTransaction(_t);
  }
}

void editEntry() {
  id=_getText1.text;
  priceCheck();
  if (num_validated) {
  Transaction.editTrans(id, price);
  // update transaction object in current summary object
  sum_today!.recalculate();
  }
  // end update
  if (!Transaction.trans_complete) {
    error = 'ID not found.';
    }
  else {
    error = 'Updated!';
  }
}

void editExpenses() {
  priceCheck();
if (num_validated) {
   //Summary.setExpense(price);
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

void priceCheck() {
  num_validated = false;
  try { 
    price = double.parse(_getText3.text.toString());
  }
  catch(e) {
    error = 'This is not a price tag.';
    return;
  }
    num_validated = true;
    error = '';
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

double? windowWidth = 900;
double? windowHeight = 600;
bool display_transactions = true;
bool num_validated = false;
String error = '';
String id = '';
double price = 0;
final _getText1 = TextEditingController();
final _getText3 = TextEditingController();

class _HomePageState extends State<HomePage> {

  void errorSet() {
  setState(() {
   error = error;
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
                mainAxisAlignment: MainAxisAlignment.center,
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
                            value: display_transactions,
                            onChanged: (bool value) {
                              setState(() {
                                display_transactions = value;
                              });
                            },
                          )
                          ),
                          Container(
                            margin: EdgeInsets.only(left: 10),
                            child: Text(display_transactions ? 'Transactions Table' : 'Summary Table',
                              style: TextStyle(fontSize: 15)
                            ),
                          ),
                          
                        ])
                      ),
                      SizedBox(
                        height: windowHeight! * 0.37,
                        width: windowWidth! * 0.5,
                        child: display_transactions ? transaction_table() : summary_table,
                      ),
                    ],
                  ),
                ),

                //right part
                Container(
                  height: windowHeight! * 0.81, width: windowWidth! * 0.3,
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

                    Row(
                      mainAxisAlignment: .spaceEvenly,
                      children: [
                      ElevatedButton(
                        onPressed:(){
                          addEntry();
                          errorSet();
                        }, child: const Text('Add Entry')
                      ),
                      ElevatedButton(
                        onPressed:(){
                          //editExpenses();
                          errorSet();
                        }, child: const Text('Edit Expenses')
                      ),
                    ],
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

                    ],
                    ),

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

