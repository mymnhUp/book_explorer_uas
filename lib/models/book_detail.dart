/// Detail buku dari endpoint /works/{id}.json dan /works/{id}/ratings.json.
class BookDetail {
  final String? description;
  final List<String> subjects;
  final String? firstPublishDate;
  final double? ratingAverage;
  final int ratingCount;

  const BookDetail({
    this.description,
    this.subjects = const [],
    this.firstPublishDate,
    this.ratingAverage,
    this.ratingCount = 0,
  });

  factory BookDetail.fromJson(
      Map<String, dynamic> work,
      Map<String, dynamic>? ratings,
      ) {
    final summary = ratings?['summary'];

    double? average;
    int count = 0;

    if (summary is Map) {
      average = (summary['average'] as num?)?.toDouble();
      count = (summary['count'] as num?)?.toInt() ?? 0;
    }

    final subjectsRaw = work['subjects'];

    return BookDetail(
      description: _cleanDescription(work['description']),
      subjects: subjectsRaw is List
          ? subjectsRaw.map((e) => e.toString()).take(8).toList()
          : const [],
      firstPublishDate: work['first_publish_date']?.toString(),
      ratingAverage: average,
      ratingCount: count,
    );
  }

  /// Deskripsi dari Open Library bisa berupa String atau {type, value}.
  /// Teks juga sering memuat markdown/tautan, jadi dibersihkan dulu.
  static String? _cleanDescription(dynamic raw) {
    String? text;

    if (raw is String) {
      text = raw;
    } else if (raw is Map && raw['value'] != null) {
      text = raw['value'].toString();
    }

    if (text == null) return null;

    text = text.split('----------').first;
    text = text.replaceAllMapped(
      RegExp(r'\[([^\]]+)\]\([^)]*\)'),
          (m) => m.group(1) ?? '',
    );
    text = text.replaceAll(RegExp(r'\r\n?'), '\n').trim();

    return text.isEmpty ? null : text;
  }
}
