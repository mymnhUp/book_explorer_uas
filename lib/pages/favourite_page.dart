import 'package:flutter/material.dart';
import '../services/favorites_service.dart';
import '../widgets/book_list_tile.dart';
import 'detail_page.dart';

/// Halaman baru (UAS): daftar buku favorit pengguna.
class FavouritePage extends StatelessWidget {
  const FavouritePage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FavoritesService.instance;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F9FC),
        elevation: 0,
        title: const Text(
          'Favourite',
          style: TextStyle(
            color: Color(0xFF1A202C),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: ListenableBuilder(
        listenable: service,
        builder: (context, _) {
          final books = service.items;

          if (books.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 52,
                      color: Color(0xFF98A2B3),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Belum ada buku favorit',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Buka detail buku lalu ketuk ikon hati untuk menyimpannya di sini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF667085),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];

              return Dismissible(
                key: ValueKey(book.id),
                direction: DismissDirection.endToStart,
                onDismissed: (_) => service.toggle(book),
                background: Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.only(right: 20),
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE11D48),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.white,
                  ),
                ),
                child: BookListTile(
                  book: book,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailPage(book: book),
                      ),
                    );
                  },
                  trailing: IconButton(
                    onPressed: () => service.toggle(book),
                    icon: const Icon(
                      Icons.favorite_rounded,
                      color: Color(0xFFE11D48),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
