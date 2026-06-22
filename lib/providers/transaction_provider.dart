import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction.dart';

class TransactionProvider extends ChangeNotifier {
  static const _boxName = 'transactions';
  late Box<Transaction> _box;
  final _uuid = const Uuid();

  TransactionCategory? _filterCategory;
  TransactionCategory? get filterCategory => _filterCategory;

  List<Transaction> get all =>
      _box.values.toList().reversed.toList();

  List<Transaction> get filtered {
    if (_filterCategory == null) return all;
    return all
        .where((t) => t.category == _filterCategory)
        .toList();
  }

  double get totalExpense => all
      .where((t) => t.type == TransactionType.expense)
      .fold(0, (s, t) => s + t.amount);

  double get totalIncome => all
      .where((t) => t.type == TransactionType.income)
      .fold(0, (s, t) => s + t.amount);

  double get balance => totalIncome - totalExpense;

  Map<TransactionCategory, double> get expenseByCategory {
    final map = <TransactionCategory, double>{};
    for (final t in all.where((t) => t.type == TransactionType.expense)) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  List<double> get last7DaysExpenses {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = DateTime(now.year, now.month, now.day - (6 - i));
      return all
          .where((t) =>
              t.type == TransactionType.expense &&
              t.date.year == day.year &&
              t.date.month == day.month &&
              t.date.day == day.day)
          .fold(0.0, (s, t) => s + t.amount);
    });
  }

  Future<void> init() async {
    _box = await Hive.openBox<Transaction>(_boxName);
    if (_box.isEmpty) _seedData();
    notifyListeners();
  }

  void setFilter(TransactionCategory? cat) {
    _filterCategory = cat;
    notifyListeners();
  }

  Future<void> add({
    required String name,
    required double amount,
    required TransactionType type,
    required TransactionCategory category,
  }) async {
    final tx = Transaction(
      id: _uuid.v4(),
      name: name,
      amount: amount,
      type: type,
      category: category,
      date: DateTime.now(),
    );
    await _box.put(tx.id, tx);
    notifyListeners();
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
    notifyListeners();
  }

  void _seedData() {
    final now = DateTime.now();
    final seeds = [
      Transaction(
        id: _uuid.v4(),
        name: 'Makan siang warung',
        amount: 35000,
        type: TransactionType.expense,
        category: TransactionCategory.food,
        date: now,
      ),
      Transaction(
        id: _uuid.v4(),
        name: 'Gojek ke kantor',
        amount: 22000,
        type: TransactionType.expense,
        category: TransactionCategory.transport,
        date: now,
      ),
      Transaction(
        id: _uuid.v4(),
        name: 'Gaji freelance',
        amount: 1500000,
        type: TransactionType.income,
        category: TransactionCategory.other,
        date: now.subtract(const Duration(days: 1)),
      ),
      Transaction(
        id: _uuid.v4(),
        name: 'Belanja Indomaret',
        amount: 78000,
        type: TransactionType.expense,
        category: TransactionCategory.shopping,
        date: now.subtract(const Duration(days: 1)),
      ),
      Transaction(
        id: _uuid.v4(),
        name: 'Netflix',
        amount: 54000,
        type: TransactionType.expense,
        category: TransactionCategory.entertainment,
        date: now.subtract(const Duration(days: 2)),
      ),
      Transaction(
        id: _uuid.v4(),
        name: 'Kopi Kenangan',
        amount: 29000,
        type: TransactionType.expense,
        category: TransactionCategory.food,
        date: now.subtract(const Duration(days: 2)),
      ),
      Transaction(
        id: _uuid.v4(),
        name: 'Bensin motor',
        amount: 50000,
        type: TransactionType.expense,
        category: TransactionCategory.transport,
        date: now.subtract(const Duration(days: 3)),
      ),
    ];
    for (final s in seeds) {
      _box.put(s.id, s);
    }
  }
}