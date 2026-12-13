
import 'package:flutter/material.dart';

// Menampilkan pesan singkat
void pesan(BuildContext context, String teks) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(teks),
        behavior: SnackBarBehavior.floating,
      ),
    );
}

// Dialog konfirmasi
Future<bool> konfirmasi(
    BuildContext context,
    String judul,
    String isi,
    ) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(judul),
      content: Text(isi),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Ya'),
        ),
      ],
    ),
  );

  return hasil ?? false;
}

// Navigasi ke halaman lain
Future<T?> buka<T>(
    BuildContext context,
    Widget halaman,
    ) {
  return Navigator.push<T>(
    context,
    MaterialPageRoute(
      builder: (_) => halaman,
    ),
  );
}

// Tampilan ketika data kosong
class Kosong extends StatelessWidget {
  final String teks;

  const Kosong(
      this.teks, {
        super.key,
      });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 52,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              teks,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
