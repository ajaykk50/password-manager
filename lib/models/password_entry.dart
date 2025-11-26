import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'password_entry.g.dart';

@HiveType(typeId: 0)
class PasswordEntry extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String username;

  @HiveField(3)
  String password;

  @HiveField(4)
  String category;

  @HiveField(5)
  String? notes;

  @HiveField(6)
  final DateTime creationDate;

  @HiveField(7)
  DateTime? expiryDate;

  @HiveField(8)
  int? expiryDurationDays;

  PasswordEntry({
    String? id,
    required this.title,
    required this.username,
    required this.password,
    required this.category,
    this.notes,
    required this.creationDate,
    this.expiryDate,
    this.expiryDurationDays,
  }) : id = id ?? const Uuid().v4();

  bool get isExpired {
    if (expiryDate == null) return false;
    return DateTime.now().isAfter(expiryDate!);
  }

  bool get isExpiringSoon {
    if (expiryDate == null) return false;
    final now = DateTime.now();
    final difference = expiryDate!.difference(now).inDays;
    return difference >= 0 && difference <= 3; // Expiring in 3 days or less
  }
}
