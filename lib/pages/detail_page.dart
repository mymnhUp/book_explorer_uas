import 'package:flutter/material.dart';
import '../models/book.dart';
import '../models/book_detail.dart';
import '../services/api_service.dart';
import '../services/favorites_service.dart';

class DetailPage extends StatefulWidget {
  final Book book;

  const DetailPage({
    super.key,
    required this.book,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final ApiService _apiService = ApiService();

  late Future<BookDetail> _detailFuture;

  @override
  void initState() {
    super.initState();
    _detailFuture = _apiService.getBookDetail(widget.book.id);
  }

  void _reloadDetail() {
    setState(() {
      _detailFuture = _apiService.getBookDetail(widget.book.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;

    final imageUrl = book.thumbnail?.replaceFirst(
      'http://',
      'https://',
    );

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
        title: const Text(
          'Book Details',
          style: TextStyle(
            color: Color(0xFF1A202C),
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          ListenableBuilder(
            listenable: FavoritesService.instance,
            builder: (context, _) {
              final isFav = FavoritesService.instance.isFavorite(book.id);

              return IconButton(
                tooltip: isFav ? 'Hapus dari favorit' : 'Tambah ke favorit',
                onPressed: () {
                  FavoritesService.instance.toggle(book);

                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      duration: const Duration(seconds: 2),
                      content: Text(
                        isFav
                            ? 'Dihapus dari favorit'
                            : 'Ditambahkan ke favorit',
                      ),
                    ),
                  );
                },
                icon: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFav
                      ? const Color(0xFFE11D48)
                      : const Color(0xFF1A202C),
                ),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          24,
          10,
          24,
          30,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 300,
                width: 210,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: const Color(0xFFE9EEF8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: imageUrl != null
                      ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (context, error, stackTrace) {
                      return const Icon(
                        Icons.book,
                        size: 70,
                        color: Color(0xFF718096),
                      );
                    },
                  )
                      : const Icon(
                    Icons.book,
                    size: 70,
                    color: Color(0xFF718096),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            Text(
              book.title,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A202C),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              book.authors.join(', '),
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF667085),
              ),
            ),

            const SizedBox(height: 18),

            // Bagian di bawah ini bergantung pada data detail dari API,
            // sehingga ditangani dengan FutureBuilder.
            FutureBuilder<BookDetail>(
              future: _detailFuture,
              builder: (context, snapshot) {
                final isLoading =
                    snapshot.connectionState != ConnectionState.done;
                final detail = snapshot.data;

                final rating = detail?.ratingAverage ?? book.rating;
                final published =
                    book.publishedDate ?? detail?.firstPublishDate;

                final categories = book.categories.isNotEmpty
                    ? book.categories
                    : (detail?.subjects ?? <String>[]);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (rating != null)
                          _InfoChip(
                            icon: Icons.star,
                            text: (detail != null &&
                                detail.ratingCount > 0)
                                ? '${rating.toStringAsFixed(1)} '
                                '(${detail.ratingCount})'
                                : rating.toStringAsFixed(1),
                          ),

                        if (published != null)
                          _InfoChip(
                            icon: Icons.calendar_today_outlined,
                            text: published,
                          ),

                        if (book.pageCount != null)
                          _InfoChip(
                            icon: Icons.menu_book_outlined,
                            text: '${book.pageCount} pages',
                          ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    if (categories.isNotEmpty) ...[
                      const Text(
                        'Categories',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A202C),
                        ),
                      ),

                      const SizedBox(height: 10),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: categories
                            .take(book.categories.isNotEmpty ? 3 : 6)
                            .map(
                              (category) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F0FF),
                              borderRadius:
                              BorderRadius.circular(20),
                            ),
                            child: Text(
                              category,
                              style: const TextStyle(
                                color: Color(0xFF2563EB),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        )
                            .toList(),
                      ),

                      const SizedBox(height: 28),
                    ],

                    const Text(
                      'About this book',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A202C),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // LOADING
                    if (isLoading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF2563EB),
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Memuat deskripsi buku...',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF667085),
                              ),
                            ),
                          ],
                        ),
                      )
                    // ERROR
                    else if (snapshot.hasError)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Deskripsi tidak dapat dimuat. '
                                  'Periksa koneksi internet kamu.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF667085),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: _reloadDetail,
                              icon: const Icon(
                                Icons.refresh_rounded,
                                size: 18,
                              ),
                              label: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      )
                    // SUCCESS
                    else
                      Text(
                        detail?.description ??
                            book.description ??
                            'No description available for this book.',
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.6,
                          color: Color(0xFF667085),
                        ),
                      ),
                  ],
                );
              },
            ),

            const SizedBox(height: 25),

            if (book.publisher != null)
              Row(
                children: [
                  const Icon(
                    Icons.business_outlined,
                    size: 20,
                    color: Color(0xFF667085),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      book.publisher!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF667085),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoChip({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: const Color(0xFF2563EB),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF475467),
            ),
          ),
        ],
      ),
    );
  }
}
