import 'package:flutter/material.dart';
import '../models/book.dart';
import '../models/book_category.dart';
import '../services/api_service.dart';
import '../widgets/book_list_tile.dart';
import '../widgets/error_view.dart';
import 'detail_page.dart';

enum BookSort { relevance, title, newest }

/// Halaman baru (UAS): buku berdasarkan kategori.
/// Data diambil dari API dengan FutureBuilder (loading / success / error).
class CategoryPage extends StatefulWidget {
  final BookCategory category;

  const CategoryPage({super.key, required this.category});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  final ApiService _apiService = ApiService();

  late Future<List<Book>> _booksFuture;

  String _filter = '';
  BookSort _sort = BookSort.relevance;

  @override
  void initState() {
    super.initState();
    _booksFuture = _apiService.getBooksBySubject(widget.category.subject);
  }

  void _reload() {
    setState(() {
      _booksFuture = _apiService.getBooksBySubject(widget.category.subject);
    });
  }

  /// Pengolahan data: filter judul/penulis lalu urutkan.
  List<Book> _process(List<Book> books) {
    final keyword = _filter.trim().toLowerCase();

    final result = books.where((book) {
      if (keyword.isEmpty) return true;
      return book.title.toLowerCase().contains(keyword) ||
          book.authors.any((a) => a.toLowerCase().contains(keyword));
    }).toList();

    switch (_sort) {
      case BookSort.title:
        result.sort(
              (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        break;
      case BookSort.newest:
        result.sort((a, b) {
          final ya = int.tryParse(a.publishedDate ?? '') ?? 0;
          final yb = int.tryParse(b.publishedDate ?? '') ?? 0;
          return yb.compareTo(ya);
        });
        break;
      case BookSort.relevance:
        break;
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.category;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F9FC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Color(0xFF1A202C),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          category.name,
          style: const TextStyle(
            color: Color(0xFF1A202C),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: FutureBuilder<List<Book>>(
        future: _booksFuture,
        builder: (context, snapshot) {
          // LOADING
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Color(0xFF2563EB)),
                  SizedBox(height: 14),
                  Text(
                    'Memuat buku...',
                    style: TextStyle(color: Color(0xFF667085)),
                  ),
                ],
              ),
            );
          }

          // ERROR
          if (snapshot.hasError) {
            return ErrorView(
              title: 'Gagal memuat kategori',
              onRetry: _reload,
            );
          }

          // SUCCESS
          final allBooks = snapshot.data ?? [];

          if (allBooks.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada buku pada kategori ini.',
                style: TextStyle(color: Color(0xFF667085)),
              ),
            );
          }

          final books = _process(allBooks);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: TextField(
                    onChanged: (value) => setState(() => _filter = value),
                    decoration: InputDecoration(
                      hintText: 'Cari di ${category.name}...',
                      hintStyle: const TextStyle(
                        color: Color(0xFF98A2B3),
                        fontSize: 14,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: Color(0xFF667085),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 15,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _sortChip('Relevansi', BookSort.relevance),
                    _sortChip('Judul A-Z', BookSort.title),
                    _sortChip('Terbaru', BookSort.newest),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${books.length} buku ditemukan',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF667085),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: books.isEmpty
                    ? const Center(
                  child: Text(
                    'Tidak ada buku yang cocok.',
                    style: TextStyle(color: Color(0xFF667085)),
                  ),
                )
                    : RefreshIndicator(
                  onRefresh: () async => _reload(),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: books.length,
                    itemBuilder: (context, index) {
                      final book = books[index];

                      return BookListTile(
                        book: book,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailPage(book: book),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sortChip(String label, BookSort value) {
    final isSelected = _sort == value;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        showCheckmark: false,
        onSelected: (_) => setState(() => _sort = value),
        selectedColor: const Color(0xFF2563EB),
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isSelected ? Colors.white : const Color(0xFF667085),
        ),
        side: BorderSide(
          color: isSelected
              ? const Color(0xFF2563EB)
              : const Color(0xFFE2E8F0),
        ),
      ),
    );
  }
}
