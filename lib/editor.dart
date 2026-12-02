import 'package:flutter/material.dart';
import 'transactions.dart';

class TransactionEditor extends StatefulWidget {
  const TransactionEditor({
    super.key,
    required this.summary,
    required this.onDataChanged,
  });

  final Summary summary;
  final VoidCallback onDataChanged;

  @override
  State<TransactionEditor> createState() => _TransactionEditorState();
}

class _TransactionEditorState extends State<TransactionEditor> {
  final _getText1 = TextEditingController();
  final _getText3 = TextEditingController();
  bool _numValidated = false;
  String _error = '';
  String _id = '';
  double _price = 0;

  @override
  void dispose() {
    _getText1.dispose();
    _getText3.dispose();
    super.dispose();
  }

  void _addEntry() {
    _priceCheck();
    if (_numValidated) {
      final transaction = Transaction.createNow(_price);
      widget.summary.addTransaction(transaction);
      widget.onDataChanged();
      _error = '';
    }
  }

  void _editEntry() {
    _id = _getText1.text;
    _priceCheck();
    if (_numValidated) {
      Summary.editTransAndSyncSummary(_id, _price);
      widget.onDataChanged();
      if (!Transaction.trans_complete) {
        _error = 'ID Not Found!';
      } else {
        _error = 'Updated!';
      }
    }
    else {
      return;
    }
  }

  void _deleteEntry() {
    _id = _getText1.text;
    Transaction.deleteTrans(_id);
    widget.summary.deleteTransaction(_id);
    widget.onDataChanged();
    if (!Transaction.trans_complete) {
      _error = 'ID Not Found!';
    } else {
      _error = 'Deleted!';
    }
  }

  void _priceCheck() {
    _numValidated = false;
    try {
      _price = double.parse(_getText3.text.toString());
    } catch (e) {
      _error = 'This is not a price tag.';
      return;
    }
    _numValidated = true;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: .spaceEvenly,
      crossAxisAlignment: .center,
      children: [
        Text('Insert Price:', style: TextStyle(color: Colors.black)),
        SizedBox(
          width: 120,
          height: 60,
          child: TextField(
            controller: _getText3,
            decoration: InputDecoration(border: OutlineInputBorder()),
            maxLength: 8,
          ),
        ),
        ElevatedButton(
          onPressed: () {
            setState(_addEntry);
          },
          child: const Text('Add Entry'),
        ),
        Text('Insert ID:', style: TextStyle(color: Colors.black)),
        SizedBox(
          width: 90,
          height: 60,
          child: TextField(
            controller: _getText1,
            decoration: InputDecoration(border: OutlineInputBorder()),
            maxLength: 4,
          ),
        ),
        Row(
          mainAxisAlignment: .spaceEvenly,
          children: [
            ElevatedButton(
              onPressed: () {
                setState(_editEntry);
              },
              child: const Text('Edit Entry'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(_deleteEntry);
              },
              child: const Text('Delete Entry'),
            ),
          ],
        ),
        Text(_error, style: TextStyle(color: Colors.red)),
      ],
    );
  }
}

class SummaryEditor extends StatefulWidget {
  const SummaryEditor({
    super.key,
    required this.summary,
    required this.onDataChanged,
  });

  final Summary summary;
  final VoidCallback onDataChanged;

  @override
  State<SummaryEditor> createState() => _SummaryEditorState();
}

class _SummaryEditorState extends State<SummaryEditor> {
  final _expenseController = TextEditingController();
  String _error = '';
  String _r_status = "Click the button to analyze your sales!";
  double _r = 0.00;

  @override
  void dispose() {
    _expenseController.dispose();
    super.dispose();
  }

  void _editExpenses() {
    final expense = double.tryParse(_expenseController.text);
    if (expense == null) {
      setState(() {
        _error = 'This is not a price tag.';
      });
      return;
    }
    widget.summary.updateExpenses(expense);
    setState(() {
      _error = "Updated!";
    });
    widget.onDataChanged();
  }

  void _analyze(){
    _r = Summary.calcR();
    if (_r.isNaN || _r < -1 || _r > 1) {
      _r_status = "r value is invalid.";
    } else if (_r > 0.25) {
      _r_status = "Given the transaction volume trend (r = "+(_r.toStringAsFixed(2))+"), your sales activity is continuously increasing.";
    } else if (_r >= -0.25) {
      _r_status = "Given the transaction volume trend (r = "+(_r.toStringAsFixed(2))+"), your sales activity is currently stagnating.";
    } else {
      _r_status = "Given the transaction volume trend (r = "+(_r.toStringAsFixed(2))+"), your sales activity is continuously declining.";
    }
    print(_r_status);
    widget.onDataChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: .spaceEvenly,
      crossAxisAlignment: .center,
      children: [
        Text('Insert Expenses:', style: TextStyle(color: Colors.black)),
        SizedBox(
          width: 120,
          height: 60,
          child: TextField(
            controller: _expenseController,
            decoration: InputDecoration(border: OutlineInputBorder()),
            maxLength: 8,
          ),
        ),
        ElevatedButton(
          onPressed: _editExpenses,
          child: const Text('Edit Expenses'),
        ),
        Text(_error, style: TextStyle(color: Colors.red)),
        Text(_r_status, style: TextStyle(color: Colors.black)),
        ElevatedButton(
          onPressed: _analyze,
          child: const Text('Analyze'),
        ),
      ],
    );
  }
}
