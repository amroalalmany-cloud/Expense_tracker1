import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
// ignore: unnecessary_import
import 'package:sqflite/sqflite.dart' hide Transaction;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;

import '../models/transation.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'expenses.db';
  static const _dbVersion = 1;
  static const _table = 'transactions';
  static const _prefsKey = 'transactions';

  Database? _db;

  static void initFfi() {
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    final path = p.join(dir, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            amount REAL,
            date TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertTransaction(Transaction tx) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final transactions = await getTransactions();
      final newTx = Transaction(
        id: tx.id ?? DateTime.now().millisecondsSinceEpoch,
        title: tx.title,
        amount: tx.amount,
        date: tx.date,
      );
      final updated = [...transactions, newTx];
      await prefs.setStringList(
        _prefsKey,
        updated.map((transaction) => jsonEncode(transaction.toMap())).toList(),
      );
      return 1;
    }

    final db = await database;
    return db.insert(_table, tx.toMap());
  }

  Future<List<Transaction>> getTransactions() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(_prefsKey) ?? <String>[];
      return raw
          .map((item) => Transaction.fromMap(jsonDecode(item) as Map<String, dynamic>))
          .toList();
    }

    final db = await database;
    final rows = await db.query(_table, orderBy: 'id ASC');
    return rows.map((row) => Transaction.fromMap(row)).toList();
  }

  Future<int> deleteTransaction(int id) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final transactions = await getTransactions();
      final updated = transactions.where((transaction) => transaction.id != id).toList();
      await prefs.setStringList(
        _prefsKey,
        updated.map((transaction) => jsonEncode(transaction.toMap())).toList(),
      );
      return 1;
    }

    final db = await database;
    return db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
}
