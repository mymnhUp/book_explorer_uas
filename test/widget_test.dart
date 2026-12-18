import 'package:flutter_test/flutter_test.dart';

import 'package:book_explorer/models/book.dart';
import 'package:book_explorer/models/book_detail.dart';

void main() {
  group('Book model', () {
    test('fromJson membaca hasil pencarian (UTS)', () {
      final book = Book.fromJson({
        'key': '/works/OL1W',
        'title': 'Dune',
        'author_name': ['Frank Herbert'],
        'cover_i': 123,
        'first_publish_year': 1965,
        'ratings_average': 4.2,
        'number_of_pages_median': 412,
      });

      expect(book.title, 'Dune');
      expect(book.authors, ['Frank Herbert']);
      expect(book.thumbnail, contains('123'));
      expect(book.publishedDate, '1965');
      expect(book.rating, 4.2);
      expect(book.pageCount, 412);
    });

    test('fromSubjectJson membaca hasil kategori (UAS)', () {
      final book = Book.fromSubjectJson({
        'key': '/works/OL2W',
        'title': 'Emma',
        'cover_id': 77,
        'first_publish_year': 1815,
        'authors': [
          {'name': 'Jane Austen'}
        ],
      });

      expect(book.authors, ['Jane Austen']);
      expect(book.thumbnail, contains('77'));
    });

    test('toJson dan fromStorage konsisten', () {
      final original = Book(
        id: '/works/OL3W',
        title: 'Test',
        authors: ['A', 'B'],
        rating: 3.5,
        pageCount: 100,
      );

      final restored = Book.fromStorage(original.toJson());

      expect(restored.id, original.id);
      expect(restored.authors, original.authors);
      expect(restored.rating, 3.5);
      expect(restored.pageCount, 100);
    });
  });

  group('BookDetail model', () {
    test('membaca deskripsi berbentuk objek dan rating', () {
      final detail = BookDetail.fromJson(
        {
          'description': {'type': '/type/text', 'value': 'Cerita seru.'},
          'subjects': ['Fantasy', 'Adventure'],
        },
        {
          'summary': {'average': 4.5, 'count': 10},
        },
      );

      expect(detail.description, 'Cerita seru.');
      expect(detail.subjects.length, 2);
      expect(detail.ratingAverage, 4.5);
      expect(detail.ratingCount, 10);
    });

    test('deskripsi String dibersihkan dari tautan markdown', () {
      final detail = BookDetail.fromJson(
        {'description': 'Lihat [situs](http://x.com) ini.'},
        null,
      );

      expect(detail.description, 'Lihat situs ini.');
      expect(detail.ratingAverage, isNull);
    });
  });
}
