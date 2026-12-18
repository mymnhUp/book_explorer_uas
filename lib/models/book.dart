class Book {
  final String id;
  final String title;
  final List<String> authors;
  final String? thumbnail;
  final String? description;
  final String? publisher;
  final String? publishedDate;
  final List<String> categories;
  final double? rating;
  final int? pageCount;
  final String? previewLink;

  Book({
    required this.id,
    required this.title,
    required this.authors,
    this.thumbnail,
    this.description,
    this.publisher,
    this.publishedDate,
    this.categories = const [],
    this.rating,
    this.pageCount,
    this.previewLink,
  });

  /// Parsing hasil pencarian (endpoint /search.json).
  factory Book.fromJson(Map<String, dynamic> json) {
    String? coverUrl;

    if (json['cover_i'] != null) {
      coverUrl =
      'https://covers.openlibrary.org/b/id/${json['cover_i']}-M.jpg';
    }

    return Book(
      id: json['key']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Untitled',
      authors: json['author_name'] != null
          ? List<String>.from(json['author_name'])
          : ['Unknown Author'],
      thumbnail: coverUrl,
      description: null,
      publisher: json['publisher'] != null &&
          (json['publisher'] as List).isNotEmpty
          ? json['publisher'][0].toString()
          : null,
      publishedDate: json['first_publish_year']?.toString(),
      categories: json['subject'] != null
          ? List<String>.from(json['subject']).take(3).toList()
          : [],
      rating: (json['ratings_average'] as num?)?.toDouble(),
      pageCount: (json['number_of_pages_median'] as num?)?.toInt(),
      previewLink: json['key'] != null
          ? 'https://openlibrary.org${json['key']}'
          : null,
    );
  }

  /// Parsing hasil endpoint kategori (/subjects/{subject}.json).
  factory Book.fromSubjectJson(Map<String, dynamic> json) {
    String? coverUrl;

    if (json['cover_id'] != null) {
      coverUrl =
      'https://covers.openlibrary.org/b/id/${json['cover_id']}-M.jpg';
    }

    final authorsRaw = json['authors'];
    final authors = authorsRaw is List
        ? authorsRaw
        .whereType<Map>()
        .map((a) => a['name']?.toString() ?? '')
        .where((name) => name.isNotEmpty)
        .toList()
        : <String>[];

    final subjectsRaw = json['subject'];
    final subjects = subjectsRaw is List
        ? subjectsRaw.map((e) => e.toString()).take(3).toList()
        : <String>[];

    return Book(
      id: json['key']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Untitled',
      authors: authors.isEmpty ? ['Unknown Author'] : authors,
      thumbnail: coverUrl,
      publishedDate: json['first_publish_year']?.toString(),
      categories: subjects,
      previewLink: json['key'] != null
          ? 'https://openlibrary.org${json['key']}'
          : null,
    );
  }

  /// Dipakai untuk menyimpan buku favorit secara lokal.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'authors': authors,
      'thumbnail': thumbnail,
      'description': description,
      'publisher': publisher,
      'publishedDate': publishedDate,
      'categories': categories,
      'rating': rating,
      'pageCount': pageCount,
      'previewLink': previewLink,
    };
  }

  factory Book.fromStorage(Map<String, dynamic> json) {
    return Book(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Untitled',
      authors: json['authors'] is List
          ? List<String>.from(json['authors'])
          : ['Unknown Author'],
      thumbnail: json['thumbnail']?.toString(),
      description: json['description']?.toString(),
      publisher: json['publisher']?.toString(),
      publishedDate: json['publishedDate']?.toString(),
      categories: json['categories'] is List
          ? List<String>.from(json['categories'])
          : [],
      rating: (json['rating'] as num?)?.toDouble(),
      pageCount: (json['pageCount'] as num?)?.toInt(),
      previewLink: json['previewLink']?.toString(),
    );
  }
}
