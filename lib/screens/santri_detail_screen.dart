
import 'package:flutter/material.dart';

import '../data/db.dart';
import '../data/models.dart';
import '../utils.dart';
import 'common.dart';
import 'hafalan_form_screen.dart';
import 'santri_form_screen.dart';

class SantriDetailScreen extends StatefulWidget {
  final Santri santri;

  const SantriDetailScreen({
    super.key,
    required this.santri,
  });

  @override
  State<SantriDetailScreen> createState() =>
      _SantriDetailScreenState();
}

class _SantriDetailScreenState
    extends State<SantriDetailScreen> {
  late Santri _santri = widget.santri;
  List<Hafalan>? _hafalan;
  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final semua = await Db.instance.daftarSantri();
      final hafalan =
      await Db.instance.riwayatHafalan(_santri.id!);

      if (!mounted) return;

      setState(() {
        _santri = semua.firstWhere(
              (s) => s.id == _santri.id,
          orElse: () => _santri,
        );
        _hafalan = hafalan;
        _memuat = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Gagal memuat riwayat hafalan.';
        _memuat = false;
      });
    }
  }

  Future<void> _buka(Widget halaman) async {
    await buka(context, halaman);
    if (mounted) {
      await _muat();
    }
  }

  Future<void> _hapus() async {
    final ya = await konfirmasi(
      context,
      'Hapus santri?',
      'Seluruh presensi dan hafalan ${_santri.nama} ikut terhapus.',
    );

    if (!ya) return;

    await Db.instance.hapusSantri(_santri.id!);

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_santri.nama),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit),
            onPressed: () => _buka(
              SantriFormScreen(santri: _santri),
            ),
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete),
            onPressed: _hapus,
          ),
        ],
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            child: ListTile(
              title: Text(
                'NIS ${_santri.nis} • Kelas ${_santri.kelas}',
              ),
              subtitle: Text(
                'WA Ortu: ${_santri.noWaOrtu}\n${_santri.alamat}',
              ),
            ),
          ),

          // Tombol Setoran Hafalan
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.menu_book),
                label: const Text('Tambah Setoran Hafalan'),
                onPressed: () => _buka(
                  HafalanFormScreen(santri: _santri),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Riwayat Hafalan',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),

          Expanded(child: _timeline()),
        ],
      ),
    );
  }

  Widget _timeline() {
    if (_memuat) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _muat,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    final data = _hafalan ?? [];

    if (data.isEmpty) {
      return const Kosong(
        'Belum ada setoran hafalan.',
      );
    }

    final warna = Theme.of(context).colorScheme;

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: data.length,
      itemBuilder: (context, i) {
        final h = data[i];

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                children: [
                  const SizedBox(height: 18),
                  CircleAvatar(
                    radius: 6,
                    backgroundColor: warna.primary,
                  ),
                  Expanded(
                    child: Container(
                      width: 2,
                      color: warna.outlineVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Card(
                  child: ListTile(
                    title: Text(
                      '${h.surah} ${h.ayatAwal}-${h.ayatAkhir}',
                    ),
                    subtitle: Text(
                      '${tanggalIndoIso(h.tanggalSetor)} • ${h.jenis}'
                          '${h.catatan.isEmpty ? '' : '\n${h.catatan}'}',
                    ),
                    onTap: () => _buka(
                      HafalanFormScreen(
                        santri: _santri,
                        hafalan: h,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
