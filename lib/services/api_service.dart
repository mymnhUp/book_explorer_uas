import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';
import '../models/book_detail.dart';

class ApiService {
  static const String _host = 'https://openlibrary.org';
  static const String baseUrl = '$_host/search.json';

  static const Map<String, String> _headers = {
    'User-Agent': 'BookExplorer/2.0',
  };

  /// Helper umum: kirim GET, cek status respons, lalu decode JSON.
  Future<Map<String, dynamic>> _getJson(Uri url) async {
    final response = await http
        .get(url, headers: _headers)
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mengambil data (Status: ${response.statusCode})',
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Format respons tidak valid');
    }

    return decoded;
  }

  // ---------------- UTS: pencarian buku ----------------
  Future<List<Book>> searchBooks(String query) async {
    final url = Uri.parse(
      '$baseUrl?q=${Uri.encodeQueryComponent(query)}'
          '&limit=20'
          '&fields=key,title,author_name,cover_i,'
          'first_publish_year,publisher,subject,'
          'ratings_average,number_of_pages_median',
    );

    final data = await _getJson(url);
    final List<dynamic> docs = data['docs'] ?? [];

    return docs
        .map((item) => Book.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // ---------------- UAS: buku per kategori ----------------
  Future<List<Book>> getBooksBySubject(
      String subject, {
        int limit = 30,
      }) async {
    final slug = subject.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '_');

    final url = Uri.parse(
      '$_host/subjects/${Uri.encodeComponent(slug)}.json?limit=$limit',
    );

    final data = await _getJson(url);
    final works = data['works'];

    if (works is! List) return [];

    return works
        .whereType<Map<String, dynamic>>()
        .map(Book.fromSubjectJson)
        .toList();
  }

  // ---------------- UAS: detail buku ----------------
  /// [workKey] berbentuk "/works/OL123W".
  Future<BookDetail> getBookDetail(String workKey) async {
    if (!workKey.startsWith('/works/')) {
      throw Exception('ID buku tidak valid');
    }

    final workFuture = _getJson(Uri.parse('$_host$workKey.json'));

    // Rating bersifat opsional: bila gagal, detail tetap ditampilkan.
    final ratingsFuture = _getJson(Uri.parse('$_host$workKey/ratings.json'))
        .then<Map<String, dynamic>?>((value) => value)
        .catchError((_) => null);

    final work = await workFuture;
    final ratings = await ratingsFuture;

    return BookDetail.fromJson(work, ratings);
  }
}
