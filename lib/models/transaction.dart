import 'package:hive/hive.dart';

part 'transaction.g.dart';

@HiveType(typeId: 0)
enum TransactionType {
  @HiveField(0)
  expense,
  @HiveField(1)
  income,
}

@HiveType(typeId: 1)
enum TransactionCategory {
  @HiveField(0)
  food,
  @HiveField(1)
  transport,
  @HiveField(2)
  shopping,
  @HiveField(3)
  entertainment,
  @HiveField(4)
  other,
}

@HiveType(typeId: 2)
class Transaction extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  double amount;

  @HiveField(3)
  TransactionType type;

  @HiveField(4)
  TransactionCategory category;

  @HiveField(5)
  DateTime date;

  Transaction({
    required this.id,
    required this.name,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
  });
}

extension TransactionCategoryExt on TransactionCategory {
  String get label {
    switch (this) {
      case TransactionCategory.food:
        return 'Makan';
      case TransactionCategory.transport:
        return 'Transport';
      case TransactionCategory.shopping:
        return 'Belanja';
      case TransactionCategory.entertainment:
        return 'Hiburan';
      case TransactionCategory.other:
        return 'Lainnya';
    }
  }

  String get emoji {
    switch (this) {
      case TransactionCategory.food:
        return '🍜';
      case TransactionCategory.transport:
        return '🚗';
      case TransactionCategory.shopping:
        return '🛍️';
      case TransactionCategory.entertainment:
        return '🎮';
      case TransactionCategory.other:
        return '📦';
    }
  }

  int get color {
    switch (this) {
      case TransactionCategory.food:
        return 0xFFFFF3E0;
      case TransactionCategory.transport:
        return 0xFFE3F2FD;
      case TransactionCategory.shopping:
        return 0xFFFCE4EC;
      case TransactionCategory.entertainment:
        return 0xFFEDE7F6;
      case TransactionCategory.other:
        return 0xFFF1F8E9;
    }
  }
}