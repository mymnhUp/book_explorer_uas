import 'package:flutter/material.dart';

/// Kategori buku yang dipetakan ke "subject" pada Open Library.
class BookCategory {
  final String name;
  final String subject;
  final String description;
  final IconData icon;
  final Color color;

  const BookCategory({
    required this.name,
    required this.subject,
    required this.description,
    required this.icon,
    required this.color,
  });

  static const List<BookCategory> all = [
    BookCategory(
      name: 'Fiction',
      subject: 'fiction',
      description: 'Novel dan cerita rekaan dari berbagai genre.',
      icon: Icons.auto_stories_rounded,
      color: Color(0xFF2563EB),
    ),
    BookCategory(
      name: 'Fantasy',
      subject: 'fantasy',
      description: 'Dunia magis, petualangan, dan makhluk legenda.',
      icon: Icons.castle_rounded,
      color: Color(0xFF7C3AED),
    ),
    BookCategory(
      name: 'Romance',
      subject: 'romance',
      description: 'Kisah cinta dan hubungan antar tokoh.',
      icon: Icons.favorite_rounded,
      color: Color(0xFFE11D48),
    ),
    BookCategory(
      name: 'Science',
      subject: 'science',
      description: 'Buku sains, penemuan, dan ilmu pengetahuan.',
      icon: Icons.science_rounded,
      color: Color(0xFF0891B2),
    ),
    BookCategory(
      name: 'History',
      subject: 'history',
      description: 'Peristiwa, tokoh, dan peradaban sepanjang masa.',
      icon: Icons.account_balance_rounded,
      color: Color(0xFFB45309),
    ),
    BookCategory(
      name: 'Education',
      subject: 'education',
      description: 'Bahan belajar dan referensi pendidikan.',
      icon: Icons.school_rounded,
      color: Color(0xFF16A34A),
    ),
    BookCategory(
      name: 'Mystery',
      subject: 'mystery',
      description: 'Misteri, detektif, dan teka-teki penuh kejutan.',
      icon: Icons.search_rounded,
      color: Color(0xFF475569),
    ),
    BookCategory(
      name: 'Biography',
      subject: 'biography',
      description: 'Kisah hidup tokoh-tokoh inspiratif.',
      icon: Icons.person_rounded,
      color: Color(0xFFEA580C),
    ),
  ];
}
