import 'package:flutter/material.dart';
import '../services/favorites_service.dart';

/// Halaman baru (UAS): informasi aplikasi dan pengelolaan data favorit.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus semua favorit?'),
        content: const Text('Daftar buku favorit akan dikosongkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await FavoritesService.instance.clear();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Daftar favorit dikosongkan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F9FC),
        elevation: 0,
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Color(0xFF1A202C),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _card(
            children: const [
              ListTile(
                leading: Icon(Icons.menu_book_rounded,
                    color: Color(0xFF2563EB)),
                title: Text('Book Explorer'),
                subtitle: Text('Versi 2.0.0 (UAS)'),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.public_rounded,
                    color: Color(0xFF2563EB)),
                title: Text('Sumber data'),
                subtitle: Text('Open Library API (openlibrary.org)'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _card(
            children: [
              ListenableBuilder(
                listenable: FavoritesService.instance,
                builder: (context, _) {
                  final count = FavoritesService.instance.items.length;

                  return ListTile(
                    leading: const Icon(
                      Icons.delete_outline_rounded,
                      color: Color(0xFFE11D48),
                    ),
                    title: const Text('Hapus semua favorit'),
                    subtitle: Text('$count buku tersimpan'),
                    enabled: count > 0,
                    onTap: () => _confirmClear(context),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _card({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );
  }
}
