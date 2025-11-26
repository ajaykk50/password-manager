import 'package:flutter/foundation.dart';
import '../models/password_entry.dart';
import '../services/storage_service.dart';

class PasswordProvider with ChangeNotifier {
  final StorageService _storageService = StorageService();
  List<PasswordEntry> _passwords = [];
  List<PasswordEntry> _filteredPasswords = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String? _categoryFilter;

  List<PasswordEntry> get passwords => _filteredPasswords;
  bool get isLoading => _isLoading;

  Future<void> init() async {
    await _storageService.init();
    _passwords = _storageService.getAllPasswords();
    _applyFilters();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addPassword(PasswordEntry entry) async {
    await _storageService.addPassword(entry);
    _passwords.add(entry);
    _applyFilters();
    notifyListeners();
  }

  Future<void> updatePassword(PasswordEntry entry) async {
    await _storageService.updatePassword(entry);
    final index = _passwords.indexWhere((e) => e.id == entry.id);
    if (index != -1) {
      _passwords[index] = entry;
      _applyFilters();
      notifyListeners();
    }
  }

  Future<void> deletePassword(String id) async {
    await _storageService.deletePassword(id);
    _passwords.removeWhere((e) => e.id == id);
    _applyFilters();
    notifyListeners();
  }

  void search(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void filterByCategory(String? category) {
    _categoryFilter = category;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredPasswords = _passwords.where((entry) {
      final matchesSearch =
          entry.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          entry.username.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory =
          _categoryFilter == null || entry.category == _categoryFilter;
      return matchesSearch && matchesCategory;
    }).toList();

    // Sort by expiry date (soonest first), then creation date
    _filteredPasswords.sort((a, b) {
      if (a.expiryDate != null && b.expiryDate != null) {
        return a.expiryDate!.compareTo(b.expiryDate!);
      } else if (a.expiryDate != null) {
        return -1; // a has expiry, so it comes first
      } else if (b.expiryDate != null) {
        return 1; // b has expiry, so it comes first
      } else {
        return b.creationDate.compareTo(a.creationDate); // Newest first
      }
    });
  }
}
