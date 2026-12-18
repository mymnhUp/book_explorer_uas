import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book.dart';

/// Menyimpan daftar buku favorit dan menyimpannya secara lokal
/// (shared_preferences) sehingga tetap ada saat aplikasi dibuka kembali.
class FavoritesService extends ChangeNotifier {
  FavoritesService._();

  static final FavoritesService instance = FavoritesService._();

  static const String _storageKey = 'favorite_books';

  final List<Book> _items = [];

  List<Book> get items => List.unmodifiable(_items);

  bool isFavorite(String id) => _items.any((book) => book.id == id);

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(_storageKey) ?? [];

      _items
        ..clear()
        ..addAll(
          stored.map(
                (raw) => Book.fromStorage(
              jsonDecode(raw) as Map<String, dynamic>,
            ),
          ),
        );

      notifyListeners();
    } catch (_) {
      // Data tersimpan rusak/tidak tersedia: mulai dari daftar kosong.
    }
  }

  Future<void> toggle(Book book) async {
    final index = _items.indexWhere((b) => b.id == book.id);

    if (index >= 0) {
      _items.removeAt(index);
    } else {
      _items.insert(0, book);
    }

    notifyListeners();
    await _save();
  }

  Future<void> clear() async {
    _items.clear();
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _storageKey,
        _items.map((book) => jsonEncode(book.toJson())).toList(),
      );
    } catch (_) {
      // Gagal menyimpan tidak boleh membuat aplikasi crash.
    }
  }
}
