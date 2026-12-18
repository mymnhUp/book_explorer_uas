# Book Explorer

## Deskripsi Aplikasi

Book Explorer adalah aplikasi mobile berbasis Flutter untuk mencari dan melihat informasi buku. Data buku diambil dari **Open Library API**.

- **UTS**: pencarian buku, rekomendasi, kategori (filter), dan detail buku.
- **UAS**: pengembangan lanjutan dengan halaman Kategori, detail buku dinamis dari API, daftar Favorit, dan Settings, yang seluruhnya terintegrasi melalui navigasi.

## Fitur Utama (UTS)

- Menampilkan rekomendasi buku.
- Mencari buku berdasarkan judul atau nama penulis.
- Filter kategori pada halaman Explore.
- Menampilkan cover, penulis, penerbit, tahun terbit, rating, dan jumlah halaman.
- Menampilkan pesan error apabila data gagal dimuat.

## Fitur dan Halaman Baru (UAS)

| Halaman | Cara Akses | Penjelasan |
|---|---|---|
| **Categories** (`categories_page.dart`) | Tab *Categories* di bottom navigation atau tombol *See all* pada Explore | Grid 8 kategori buku (Fiction, Fantasy, Romance, Science, History, Education, Mystery, Biography). |
| **Category Books** (`category_page.dart`) | Ketuk salah satu kategori | Mengambil buku per kategori dari endpoint `/subjects/{subject}.json`. Dilengkapi pencarian lokal, pengurutan (Relevansi / Judul A-Z / Terbaru), pull-to-refresh, serta kondisi loading, success, dan error dengan `FutureBuilder`. |
| **Book Details** (`detail_page.dart`, diperbarui) | Ketuk buku dari halaman mana pun | Mengambil deskripsi, subjek, dan rating dari `/works/{id}.json` dan `/works/{id}/ratings.json` dengan `FutureBuilder`. Memiliki tombol favorit. |
| **Favourite** (`favourite_page.dart`) | Tab *Favourite* | Daftar buku favorit yang disimpan lokal (tetap ada setelah aplikasi ditutup). Geser ke kiri atau ketuk ikon hati untuk menghapus. |
| **Settings** (`settings_page.dart`) | Tab *Settings* | Informasi aplikasi, sumber data, dan hapus semua favorit. |

Perubahan lain:

- `MainPage` sebagai kerangka bottom navigation (`IndexedStack`) menggantikan bottom navigation yang sebelumnya belum berfungsi.
- Pencarian kini juga mengambil `ratings_average` dan `number_of_pages_median` sehingga rating dan jumlah halaman terisi.
- Menambahkan izin `INTERNET` pada `AndroidManifest.xml` agar API dapat diakses pada build release.

## Teknologi dan Package

- Flutter dan Dart
- REST API Open Library dan JSON
- [`http`](https://pub.dev/packages/http): request ke API.
- [`shared_preferences`](https://pub.dev/packages/shared_preferences): menyimpan daftar favorit secara lokal.

## Struktur Project

```text
lib/
├── main.dart
├── models/
│   ├── book.dart
│   ├── book_detail.dart
│   └── book_category.dart
├── pages/
│   ├── main_page.dart
│   ├── home_page.dart
│   ├── categories_page.dart
│   ├── category_page.dart
│   ├── detail_page.dart
│   ├── favourite_page.dart
│   └── settings_page.dart
├── services/
│   ├── api_service.dart
│   └── favorites_service.dart
└── widgets/
    ├── book_card.dart
    ├── book_list_tile.dart
    └── error_view.dart
test/
└── widget_test.dart
```

## Cara Menjalankan Aplikasi

1. Pastikan Flutter SDK sudah terpasang (`flutter doctor`).
2. Clone repository:
   ```bash
   git clone <URL-REPOSITORY-UAS>
   cd book_explorer
   ```
3. Install dependency:
   ```bash
   flutter pub get
   ```
4. Hubungkan emulator atau perangkat, lalu jalankan:
   ```bash
   flutter run
   ```
5. (Opsional) Jalankan unit test:
   ```bash
   flutter test
   ```

> Aplikasi membutuhkan koneksi internet untuk memuat data buku.
