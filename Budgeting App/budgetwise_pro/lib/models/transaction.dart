import 'package:hive/hive.dart';

part 'transaction.g.dart';

@HiveType(typeId: 1)
class Transaction extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  double amount;

  @HiveField(3)
  bool isExpense;

  @HiveField(4)
  String category;

  @HiveField(5)
  DateTime date;

  @HiveField(6)
  String paymentMethod;

  @HiveField(7)
  String? note;

  @HiveField(8)
  String? receiptImage;

  @HiveField(9)
  String walletId;

  @HiveField(10)
  DateTime createdAt;

  Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.isExpense,
    required this.category,
    required this.date,
    required this.paymentMethod,
    this.note,
    this.receiptImage,
    required this.walletId,
    required this.createdAt,
  });

  Transaction copyWith({
    String? id,
    String? title,
    double? amount,
    bool? isExpense,
    String? category,
    DateTime? date,
    String? paymentMethod,
    String? note,
    String? receiptImage,
    String? walletId,
    DateTime? createdAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      isExpense: isExpense ?? this.isExpense,
      category: category ?? this.category,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      note: note ?? this.note,
      receiptImage: receiptImage ?? this.receiptImage,
      walletId: walletId ?? this.walletId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class TransactionCategory {
  final String name;
  final String icon;
  final int color;

  TransactionCategory({
    required this.name,
    required this.icon,
    required this.color,
  });
}

final List<TransactionCategory> expenseCategories = [
  TransactionCategory(name: 'Food', icon: 'restaurant', color: 0xFFFF6B6B),
  TransactionCategory(name: 'Shopping', icon: 'shopping_bag', color: 0xFF4ECDC4),
  TransactionCategory(name: 'Transportation', icon: 'directions_car', color: 0xFF45B7D1),
  TransactionCategory(name: 'Bills', icon: 'receipt', color: 0xFF96CEB4),
  TransactionCategory(name: 'Health', icon: 'local_hospital', color: 0xFFFFEAA7),
  TransactionCategory(name: 'Education', icon: 'school', color: 0xFFDDA0DD),
  TransactionCategory(name: 'Subscriptions', icon: 'subscriptions', color: 0xFF98D8C8),
  TransactionCategory(name: 'Entertainment', icon: 'movie', color: 0xFFF7DC6F),
  TransactionCategory(name: 'Travel', icon: 'flight', color: 0xFFBB8FCE),
  TransactionCategory(name: 'Others', icon: 'more_horiz', color: 0xFFBDC3C7),
];

final List<TransactionCategory> incomeCategories = [
  TransactionCategory(name: 'Salary', icon: 'work', color: 0xFF00B894),
  TransactionCategory(name: 'Freelance', icon: 'laptop', color: 0xFF3B82F6),
  TransactionCategory(name: 'Business', icon: 'business', color: 0xFFF59E0B),
  TransactionCategory(name: 'Investment', icon: 'trending_up', color: 0xFF8B5CF6),
  TransactionCategory(name: 'Allowance', icon: 'card_giftcard', color: 0xFFEC4899),
  TransactionCategory(name: 'Bonus', icon: 'stars', color: 0xFF10B981),
  TransactionCategory(name: 'Other', icon: 'more_horiz', color: 0xFF6B7280),
];

final List<String> paymentMethods = [
  'Cash',
  'GCash',
  'Maya',
  'Bank Transfer',
  'Credit Card',
  'PayPal',
  'Other',
];
