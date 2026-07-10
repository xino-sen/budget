import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 0)
class User extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String fullName;

  @HiveField(2)
  String email;

  @HiveField(3)
  String phoneNumber;

  @HiveField(4)
  String password;

  @HiveField(5)
  String? profileImage;

  @HiveField(6)
  String currency;

  @HiveField(7)
  String language;

  @HiveField(8)
  bool isDarkMode;

  @HiveField(9)
  bool biometricEnabled;

  @HiveField(10)
  bool notificationsEnabled;

  @HiveField(11)
  DateTime createdAt;

  @HiveField(12)
  DateTime? lastLogin;

  User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.password,
    this.profileImage,
    this.currency = '₱',
    this.language = 'en',
    this.isDarkMode = false,
    this.biometricEnabled = false,
    this.notificationsEnabled = true,
    required this.createdAt,
    this.lastLogin,
  });

  User copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phoneNumber,
    String? password,
    String? profileImage,
    String? currency,
    String? language,
    bool? isDarkMode,
    bool? biometricEnabled,
    bool? notificationsEnabled,
    DateTime? createdAt,
    DateTime? lastLogin,
  }) {
    return User(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      password: password ?? this.password,
      profileImage: profileImage ?? this.profileImage,
      currency: currency ?? this.currency,
      language: language ?? this.language,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }
}
