import 'package:flutter/material.dart';
import 'firestore_service.dart';
import 'package:flutter_pro_table/flutter_pro_table.dart';
import 'package:intl/intl.dart';
import 'dart:math';

class ProfitPoint {
  final DateTime datetime;
  final double dataPoint;

  const ProfitPoint({
    required this.datetime,
    required this.dataPoint,
  });
}

class ProfitSeries {
  final String name;
  final List<ProfitPoint> points;

  const ProfitSeries({
    required this.name,
    required this.points,
  });
}

class Transaction {
  static final DateFormat dateTimeFormat = DateFormat('MM/dd/yyyy - HH:mm:ss');
  static List<Transaction?> global_transactions = [];
  String trans_id = "";
  String trans_datetime = "";
  double trans_price = 0.0;
  static bool trans_complete = false;
  
  Transaction({
    this.trans_id = '',
    this.trans_datetime  = '',
    this.trans_price = 0.0,
  });

  Transaction.createNow(double price){
    trans_id = generateID();
    trans_datetime = dateTimeFormat.format(DateTime.now());
    trans_price = price;
    global_transactions.add(this);
    FirestoreService.saveTransaction(this.toMap(), trans_id);
  }
  
  Transaction.createEntryFromMap(Map<String, dynamic> data) {
    trans_id = data['trans_id']?.toString() ?? '';
    trans_datetime = data['trans_datetime']?.toString() ?? '';
    trans_price = (data['trans_price'] as num?)?.toDouble() ?? 0.0;
    FirestoreService.saveTransaction(data, trans_id);
    global_transactions.add(this);
  }

  Map<String, dynamic> toMap() {
    return {
      'trans_id': trans_id,
      'trans_datetime': trans_datetime,
      'trans_price': trans_price,
    };
  }

  static void editTrans(String id, double price) {
    Transaction? _t = searchTrans(id);
    if (_t != null) {
      _t.trans_price = price;
      FirestoreService.saveTransaction(_t.toMap(), id);
      trans_complete = true;
    }
    else { trans_complete = false; }
  }

  static void deleteTrans(String id) {
    Transaction? _t = searchTrans(id);
    if (_t != null) {
      global_transactions.remove(_t);
      FirestoreService.deleteTransaction(id);
      trans_complete = true;
    }
    else { trans_complete = false; }
  }

  static Transaction? searchTrans(String id){
    for (Transaction? _t in global_transactions) {
      if (_t!.trans_id == id) {
        return _t;
      }
    }
    return null;
  }

  static String generateID() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    String id;
    do {
      id = String.fromCharCodes(
          List.generate(4, (_) => chars.codeUnitAt(Random().nextInt(chars.length)),
        ),
      );
    // reroll if its a duplicate
    } while (searchTrans(id) != null);
    return id;
  }
}


class Summary {
  static final DateFormat dateFormat = DateFormat('MM/dd/yyyy');
  static final DateFormat docIDFormat = DateFormat('MMddyyyy');
  static List<Summary?> global_summaries = [];
  List<Transaction?> sum_transactions = [];
  String sum_date = '';
  String sum_documentID = '';
  double sum_gross_profit = 0.0;
  double sum_expenses = 0.0;
  double sum_net_profit = 0.0;
  static bool trans_complete = false;

  Summary.create(DateTime date) {
    sum_date = dateFormat.format(date);
    for (Transaction? t in Transaction.global_transactions) {
      // Since both formats start with 'MM/dd/yyyy', startsWith(sum_date) matches directly
      if (t!.trans_datetime.startsWith(sum_date)) {
        addTransaction(t);
      }
    }
    global_summaries.add(this);
  }

  Summary.createToday(){
    DateTime now = DateTime.now();
    sum_date = dateFormat.format(now);
    sum_documentID = docIDFormat.format(now);

    for (Transaction? t in Transaction.global_transactions) {
      if (t!.trans_datetime.startsWith(sum_date)) {
        addTransaction(t);
      }
    }
    global_summaries.add(this);
  }

  Summary.createEntryFromMap(Map<String, dynamic> data, documentID) {
    sum_date = data['sum_date']?.toString() ?? '';
    sum_gross_profit = (data['sum_gross_profit'] as num?)?.toDouble() ?? 0.0;
    sum_expenses = (data['sum_expenses'] as num?)?.toDouble() ?? 0.0;
    sum_net_profit = (data['sum_net_profit'] as num?)?.toDouble() ?? 0.0;
    sum_documentID = sum_date.replaceAll(RegExp(r'/'), '').trim();

    final rawList = data['sum_transactions'] as List<dynamic>? ?? [];
    sum_transactions = rawList.whereType().map((item) => Transaction.createEntryFromMap(item)).toList();
    global_summaries.add(this);
    recalculate();
  }
  
  Map<String, dynamic> toMap() {
    return {
      'sum_date': sum_date,
      'sum_gross_profit': sum_gross_profit,
      'sum_expenses': sum_expenses,
      'sum_net_profit': sum_net_profit,
      'sum_transactions': sum_transactions
          .where((t) => t != null)
          .map((t) => t!.toMap())
          .toList(),
    };
  }

  static String getDateToday(){return dateFormat.format(DateTime.now());}
  static String getDocumentIDToday(){return docIDFormat.format(DateTime.now());}

  static bool summaryExists(String date){
    Summary? _s = searchSummary(date);
    if (_s == null){
      return false;
    }
    return true;
  }

  static Summary? searchSummary(String date){
    for (Summary? s in global_summaries) {
      if (s!.sum_date == date) {
        return s;
      }
    }
    return null;
  }

  void recalculate() {
    sum_gross_profit = 0.0;
    for (Transaction? t in sum_transactions) {
      if (t != null) {
        sum_gross_profit += t.trans_price;
      }
    }
    sum_net_profit = sum_gross_profit - sum_expenses;
  }

  void addTransaction(Transaction transaction) {
    if (transaction.trans_datetime.startsWith(sum_date)) {
      sum_transactions.add(transaction);
      sum_gross_profit += transaction.trans_price;
      sum_net_profit = sum_gross_profit - sum_expenses;
      recalculate();
      FirestoreService.saveSummary(this.toMap(), sum_documentID);
    }
  }

  void deleteTransaction(String id) {
    for (Transaction? t in sum_transactions) {
      if (t!.trans_id == id) {
        sum_transactions.remove(t);
        recalculate();
        FirestoreService.saveSummary(this.toMap(), sum_documentID);
      }
    }
  }
  
  static void editTransAndSyncSummary(String trans_id, double price) {
    Transaction? _t = Transaction.searchTrans(trans_id);
    if (_t != null) {
      _t.trans_price = price;
      FirestoreService.saveTransaction(_t.toMap(), trans_id);

    // find specific summary it matches to update
    String transDate = _t.trans_datetime.substring(0, 10);
    Summary? targetSummary = Summary.searchSummary(transDate);
    if (targetSummary != null) {
      targetSummary.recalculate();
      FirestoreService.saveSummary(targetSummary.toMap(), targetSummary.sum_documentID,);
    }
      trans_complete = true;
    }
    else { trans_complete = false; }
  }

  static double calcR() {
    final datedSummaries = <MapEntry<DateTime, Summary>>[];
    for (final s in global_summaries) {
      if (s == null) continue;
      try {
        final dt = dateFormat.parse(s.sum_date);
        datedSummaries.add(MapEntry(dt, s));
      } catch (e) {
        print("can't parse dates!");
      }
    }
    final n = datedSummaries.length;
    if (n < 2) return 0.0;
    datedSummaries.sort((a, b) => a.key.compareTo(b.key));
    final baseDate = datedSummaries.first.key;
    double sumX = 0.0, sumY = 0.0, sumXY = 0.0, sumX2 = 0.0, sumY2 = 0.0;
    for (final entry in datedSummaries) {
      final x = entry.key.difference(baseDate).inDays.toDouble();
      final y = entry.value.sum_transactions.length.toDouble();
      sumX += x;
      sumY += y;
      sumXY += x * y;
      sumX2 += x * x;
      sumY2 += y * y;
    }
    final numerator = (n * sumXY) - (sumX * sumY);
    final denomX = (n * sumX2) - (sumX * sumX);
    final denomY = (n * sumY2) - (sumY * sumY);
    if (denomX <= 0 || denomY <= 0) return 0.0;
    return (numerator / sqrt(denomX * denomY)).clamp(-1.0, 1.0);
  }

  void updateExpenses(double expenses) {
    sum_expenses = expenses;
    recalculate();
    FirestoreService.editExpense(sum_date, sum_expenses, sum_net_profit);
    FirestoreService.saveSummary(this.toMap(), sum_documentID);
  }
}

ProTable<Summary?> summary_table({Key? key}) {
  return ProTable<Summary?>(
    key: key,
    enableSearch: false,
    rowKey: (s) => s!.sum_date,
    columns: [
      ProColumn(
        id: 'sum_date',
        title: 'Date',
        value: (s) => s!.sum_date
      ),
      ProColumn(
        id: 'sum_gross_profit',
        title: 'Gross Profit',
        value: (s) => s!.sum_gross_profit.toStringAsFixed(2),
      ),
      ProColumn(
        id: 'sum_expenses',
        title: 'Expenses',
        value: (s) => s!.sum_expenses.toStringAsFixed(2),
      ),
      ProColumn(
        id: 'sum_net_profit',
        title: 'Net Profit',
        value: (s) => s!.sum_net_profit.toStringAsFixed(2),
      ),
    ],
    rows: Summary.global_summaries
  );
} 
  

ProTable<Transaction?> transaction_table({Key? key}) {
  return ProTable<Transaction?>(
  key: key,
  enableSearch: false,
  rowKey: (t) => t!.trans_id,
  columns: [
    ProColumn(
      id: 'date_time',
      title: 'Date and Time',
      value: (t) => t!.trans_datetime,
    ),
    ProColumn(
      id: 'id',
      title: 'ID',
      value: (t) => t!.trans_id,
    ),
    ProColumn(
      id: 'total_price',
      title: 'Total Price',
      value: (t) => t!.trans_price,
      cellBuilder: (_, t, _) => Text('\$${t!.trans_price.toStringAsFixed(2)}'),
    ),
  ],
  rows: Transaction.global_transactions
  );
}




