
import 'package:flutter/material.dart';

void pesan(BuildContext context, String teks) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(teks)));
}

Future<bool> konfirmasi(
    BuildContext context,
    String judul,
    String isi,
    ) async {
  final ya = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(judul),
      content: Text(isi),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: const Text('Ya'),
        ),
      ],
    ),
  );
  return ya ?? false;
}

Future<T?> buka<T>(BuildContext context, Widget halaman) =>
    Navigator.push<T>(
      context,
      MaterialPageRoute(builder: (_) => halaman),
    );

class Kosong extends StatelessWidget {
  final String teks;

  const Kosong(this.teks, {super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(teks, textAlign: TextAlign.center),
    ),
  );
}
