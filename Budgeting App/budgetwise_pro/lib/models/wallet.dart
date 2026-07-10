import 'package:hive/hive.dart';

part 'wallet.g.dart';

@HiveType(typeId: 4)
class Wallet extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String type;

  @HiveField(3)
  double balance;

  @HiveField(4)
  String? accountNumber;

  @HiveField(5)
  String? bankName;

  @HiveField(6)
  int color;

  @HiveField(7)
  String icon;

  @HiveField(8)
  bool isDefault;

  @HiveField(9)
  DateTime createdAt;

  Wallet({
    required this.id,
    required this.name,
    required this.type,
    this.balance = 0.0,
    this.accountNumber,
    this.bankName,
    required this.color,
    required this.icon,
    this.isDefault = false,
    required this.createdAt,
  });

  Wallet copyWith({
    String? id,
    String? name,
    String? type,
    double? balance,
    String? accountNumber,
    String? bankName,
    int? color,
    String? icon,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return Wallet(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      accountNumber: accountNumber ?? this.accountNumber,
      bankName: bankName ?? this.bankName,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class WalletType {
  final String name;
  final String icon;
  final int color;

  WalletType({
    required this.name,
    required this.icon,
    required this.color,
  });
}

final List<WalletType> walletTypes = [
  WalletType(name: 'Cash', icon: 'payments', color: 0xFF00B894),
  WalletType(name: 'GCash', icon: 'account_balance_wallet', color: 0xFF3B82F6),
  WalletType(name: 'Maya', icon: 'credit_card', color: 0xFF8B5CF6),
  WalletType(name: 'Bank Account', icon: 'account_balance', color: 0xFFF59E0B),
  WalletType(name: 'Credit Card', icon: 'credit_score', color: 0xFFEF4444),
  WalletType(name: 'PayPal', icon: 'language', color: 0xFF3B82F6),
];
