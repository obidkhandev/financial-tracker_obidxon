import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' hide DatabaseException;
import 'package:path/path.dart' as p;

import '../../domain/entities/transaction_type.dart';
import '../../core/error/exceptions.dart';
import '../models/transaction_model.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../core/utils/logger.dart';

class LocalDataSource {
  static const _dbName = 'finance_tracker.db';
  static const _dbVersion = 1;
  static const _table = 'transactions';

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    try {
      final dbPath = await getDatabasesPath();
      final path = p.join(dbPath, _dbName);
      dLog('DB open path', path);
      return await openDatabase(
        path,
        version: _dbVersion,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE $_table (
              id TEXT PRIMARY KEY,
              date INTEGER NOT NULL,
              category TEXT NOT NULL,
              amount REAL NOT NULL,
              type TEXT NOT NULL,
              comment TEXT
            );
          ''');
          await db.execute('CREATE INDEX IF NOT EXISTS idx_date ON $_table(date DESC)');
          await db.execute('CREATE INDEX IF NOT EXISTS idx_type ON $_table(type)');
          await db.execute('CREATE INDEX IF NOT EXISTS idx_category ON $_table(category)');
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          // Add future migrations here
        },
      );
    } catch (e) {
      throw DatabaseException('Failed to open database: $e');
    }
  }

  Future<void> insertTransaction(TransactionModel model) async {
    try {
      final db = await database;
      final map = model.toMap();
      dLog('DB insert', map);
      await db.insert(_table, map, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (e) {
      throw DatabaseException('Insert failed: $e');
    }
  }

  Future<void> updateTransaction(TransactionModel model) async {
    try {
      final db = await database;
      await db.update(_table, model.toMap(), where: 'id = ?', whereArgs: [model.id]);
    } catch (e) {
      throw DatabaseException('Update failed: $e');
    }
  }

  Future<void> deleteTransaction(String id) async {
    try {
      final db = await database;
      await db.delete(_table, where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      throw DatabaseException('Delete failed: $e');
    }
  }

  Future<List<TransactionModel>> getAll() async {
    try {
      final db = await database;
      final maps = await db.query(_table, orderBy: 'date DESC');
      dLog('DB getAll count', maps.length);
      return maps.map((e) => TransactionModel.fromMap(e)).toList();
    } catch (e) {
      throw DatabaseException('Query failed: $e');
    }
  }

  Future<List<TransactionModel>> getByFilter(TransactionFilter filter) async {
    try {
      final db = await database;
      final where = <String>[];
      final args = <Object?>[];

      if (filter.type != null) {
        where.add('type = ?');
        args.add(filter.type == TransactionType.income ? 'income' : 'expense');
      }
      if (filter.from != null) {
        where.add('date >= ?');
        args.add(filter.from!.millisecondsSinceEpoch);
      }
      if (filter.to != null) {
        where.add('date <= ?');
        args.add(filter.to!.millisecondsSinceEpoch);
      }
      if (filter.categories != null && filter.categories!.isNotEmpty) {
        final placeholders = List.filled(filter.categories!.length, '?').join(',');
        where.add('category IN ($placeholders)');
        args.addAll(filter.categories!);
      }
      if (filter.search != null && filter.search!.trim().isNotEmpty) {
        where.add('comment LIKE ?');
        args.add('%${filter.search!.trim()}%');
      }

      final maps = await db.query(
        _table,
        where: where.isEmpty ? null : where.join(' AND '),
        whereArgs: args.isEmpty ? null : args,
        orderBy: 'date DESC',
      );
      dLog('DB getByFilter where', where.join(' AND '));
      dLog('DB getByFilter args', args);
      dLog('DB getByFilter count', maps.length);
      return maps.map((e) => TransactionModel.fromMap(e)).toList();
    } catch (e) {
      throw DatabaseException('Filter query failed: $e');
    }
  }

  Future<({double income, double expense, double balance})> getBalance() async {
    try {
      final db = await database;
      final incomeRes = await db.rawQuery("SELECT SUM(amount) as s FROM $_table WHERE type = 'income'");
      final expenseRes = await db.rawQuery("SELECT SUM(amount) as s FROM $_table WHERE type = 'expense'");
      final income = (incomeRes.first['s'] as num?)?.toDouble() ?? 0.0;
      final expense = (expenseRes.first['s'] as num?)?.toDouble() ?? 0.0;
      dLog('DB getBalance', {'income': income, 'expense': expense});
      return (income: income, expense: expense, balance: income - expense);
    } catch (e) {
      throw DatabaseException('Balance query failed: $e');
    }
  }

  Future<List<MonthlyPoint>> getMonthlyAnalytics(int months) async {
    try {
      final now = DateTime.now();
      final items = <MonthlyPoint>[];
      for (int i = months - 1; i >= 0; i--) {
        final monthDate = DateTime(now.year, now.month - i, 1);
        final start = DateTime(monthDate.year, monthDate.month, 1);
        final end = DateTime(monthDate.year, monthDate.month + 1, 0, 23, 59, 59, 999);
        final income = await _sumByTypeBetween('income', start, end);
        final expense = await _sumByTypeBetween('expense', start, end);
        items.add(MonthlyPoint(month: start, income: income, expense: expense));
      }
      return items;
    } catch (e) {
      throw DatabaseException('Monthly analytics failed: $e');
    }
  }

  Future<double> _sumByTypeBetween(String type, DateTime from, DateTime to) async {
    final db = await database;
    final res = await db.rawQuery(
      'SELECT SUM(amount) as s FROM $_table WHERE type = ? AND date BETWEEN ? AND ?',
      [type, from.millisecondsSinceEpoch, to.millisecondsSinceEpoch],
    );
    return (res.first['s'] as num?)?.toDouble() ?? 0.0;
  }

  Future<String> exportJson() async {
    try {
      final all = await getAll();
      return TransactionModel.encodeList(all);
    } catch (e) {
      throw DatabaseException('Export failed: $e');
    }
  }

  Future<int> importJson(String jsonString) async {
    try {
      final list = TransactionModel.decodeList(jsonString);
      int count = 0;
      final db = await database;
      await db.transaction((txn) async {
        for (final m in list) {
          await txn.insert(_table, m.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
          count++;
        }
      });
      return count;
    } catch (e) {
      throw DatabaseException('Import failed: $e');
    }
  }

  Future<File> exportToFileInDownloads(String jsonString) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'transactions_export_${DateTime.now().millisecondsSinceEpoch}.json'));
    return file.writeAsString(jsonString);
  }
}
