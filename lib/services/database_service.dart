import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../models/transaction_model.dart';

class DatabaseService {
  static sqflite.Database? _database;

  Future<void> initializeDatabase() async {
    if (_database != null) {
      return;
    }

    if (kIsWeb) {
      // Database khusus Flutter Web
      sqflite.databaseFactory = databaseFactoryFfiWeb;

      _database = await sqflite.openDatabase(
        'finance_tracker_web.db',
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE transactions (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT NOT NULL,
              amount REAL NOT NULL,
              category TEXT NOT NULL,
              type TEXT NOT NULL,
              date TEXT NOT NULL,
              note TEXT,
              receiptImagePath TEXT
            )
          ''');
        },
      );

      return;
    }

    // Database untuk Android / iOS / platform native
    final directory =
        await getApplicationDocumentsDirectory();

    final databasePath = path.join(
      directory.path,
      'finance_tracker.db',
    );

    _database = await sqflite.openDatabase(
      databasePath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            type TEXT NOT NULL,
            date TEXT NOT NULL,
            note TEXT,
            receiptImagePath TEXT
          )
        ''');
      },
    );
  }

  sqflite.Database get database {
    if (_database == null) {
      throw Exception(
        'Database belum diinisialisasi.',
      );
    }

    return _database!;
  }

  Future<int> insertTransaction(
    Transaction transaction,
  ) async {
    return database.insert(
      'transactions',
      transaction.toMap(),
      conflictAlgorithm:
          sqflite.ConflictAlgorithm.replace,
    );
  }

  Future<List<Transaction>> getAllTransactions() async {
    final maps = await database.query(
      'transactions',
      orderBy: 'date DESC',
    );

    return maps
        .map(
          (map) => Transaction.fromMap(
            Map<String, dynamic>.from(map),
          ),
        )
        .toList();
  }

  Future<List<Transaction>> getTransactionsByMonth(
    int year,
    int month,
  ) async {
    final startDate = DateTime(year, month, 1);

    final endDate =
        DateTime(year, month + 1, 0, 23, 59, 59);

    final maps = await database.query(
      'transactions',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ],
      orderBy: 'date DESC',
    );

    return maps
        .map(
          (map) => Transaction.fromMap(
            Map<String, dynamic>.from(map),
          ),
        )
        .toList();
  }

  Future<List<Transaction>> getTransactionsByCategory(
    String category,
  ) async {
    final maps = await database.query(
      'transactions',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'date DESC',
    );

    return maps
        .map(
          (map) => Transaction.fromMap(
            Map<String, dynamic>.from(map),
          ),
        )
        .toList();
  }

  Future<double> getTotalByType(
    String type,
  ) async {
    final result = await database.rawQuery(
      '''
      SELECT SUM(amount) AS total
      FROM transactions
      WHERE type = ?
      ''',
      [type],
    );

    return (result.first['total'] as num?)
            ?.toDouble() ??
        0.0;
  }

  Future<double> getTotalByCategoryAndType(
    String category,
    String type,
    int year,
    int month,
  ) async {
    final startDate = DateTime(year, month, 1);

    final endDate =
        DateTime(year, month + 1, 0, 23, 59, 59);

    final result = await database.rawQuery(
      '''
      SELECT SUM(amount) AS total
      FROM transactions
      WHERE category = ?
        AND type = ?
        AND date BETWEEN ? AND ?
      ''',
      [
        category,
        type,
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ],
    );

    return (result.first['total'] as num?)
            ?.toDouble() ??
        0.0;
  }

  Future<int> deleteTransaction(
    int id,
  ) async {
    return database.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateTransaction(
    Transaction transaction,
  ) async {
    if (transaction.id == null) {
      throw Exception(
        'ID transaksi tidak boleh null.',
      );
    }

    return database.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}