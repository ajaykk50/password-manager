import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/password_entry.dart';

class StorageService {
  static const String _boxName = 'passwords';
  static const String _keyName = 'hive_encryption_key';
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  late Box<PasswordEntry> _box;

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(PasswordEntryAdapter());

    final encryptionKey = await _getEncryptionKey();
    _box = await Hive.openBox<PasswordEntry>(
      _boxName,
      encryptionCipher: HiveAesCipher(encryptionKey),
    );
  }

  Future<Uint8List> _getEncryptionKey() async {
    String? keyString = await _secureStorage.read(key: _keyName);
    if (keyString == null) {
      final key = Hive.generateSecureKey();
      await _secureStorage.write(key: _keyName, value: base64UrlEncode(key));
      return Uint8List.fromList(key);
    } else {
      return base64Url.decode(keyString);
    }
  }

  List<PasswordEntry> getAllPasswords() {
    return _box.values.toList();
  }

  Future<void> addPassword(PasswordEntry entry) async {
    await _box.put(entry.id, entry);
  }

  Future<void> updatePassword(PasswordEntry entry) async {
    await entry.save();
  }

  Future<void> deletePassword(String id) async {
    await _box.delete(id);
  }

  Future<void> clearAll() async {
    await _box.clear();
  }
}
