
import 'package:flutter/material.dart';

import '../data/models.dart';
import 'santri_form_screen.dart';
import 'common.dart';

class SantriDetailScreen extends StatelessWidget {
  final Santri santri;

  const SantriDetailScreen({
    super.key,
    required this.santri,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Santri'),
        actions: [
          IconButton(
            tooltip: 'Edit santri',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              await buka(
                context,
                SantriFormScreen(santri: santri),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 48,
              child: Text(
                santri.nama.isNotEmpty
                    ? santri.nama[0].toUpperCase()
                    : '?',
                style: const TextStyle(fontSize: 32),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              santri.nama,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Chip(
              label: Text('Kelas ${santri.kelas}'),
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          _barisInfo(
            context,
            'NIS',
            santri.nis,
            Icons.badge_outlined,
          ),
          _barisInfo(
            context,
            'Nama Santri',
            santri.nama,
            Icons.person_outline,
          ),
          _barisInfo(
            context,
            'Kelas',
            santri.kelas,
            Icons.class_outlined,
          ),
          _barisInfo(
            context,
            'No. WhatsApp Orang Tua',
            santri.noWaOrtu,
            Icons.phone_outlined,
          ),
          _barisInfo(
            context,
            'Alamat',
            santri.alamat,
            Icons.home_outlined,
          ),
        ],
      ),
    );
  }

  Widget _barisInfo(
      BuildContext context,
      String judul,
      String isi,
      IconData ikon,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            ikon,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  isi.isEmpty ? '-' : isi,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
