
import 'package:flutter/material.dart';

import '../data/db.dart';
import '../data/models.dart';
import 'common.dart';
import 'santri_form_screen.dart';

class SantriTab extends StatefulWidget {
  const SantriTab({super.key});

  @override
  State<SantriTab> createState() => _SantriTabState();
}

class _SantriTabState extends State<SantriTab> {
  final _cari = TextEditingController();

  List<String> _kelas = [];
  String? _kelasDipilih;
  List<Santri> _santri = [];

  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  Future<void> _muatData() async {
    setState(() {
      _memuat = true;
      _error = null;
    });

    try {
      final kelas = await Db.instance.daftarKelas();
      final data = await Db.instance.daftarSantri(
        cari: _cari.text.trim(),
        kelas: _kelasDipilih,
      );

      if (!mounted) return;

      setState(() {
        _kelas = kelas;
        _santri = data;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Gagal memuat data santri.';
        _memuat = false;
      });
    }
  }

  Future<void> _tambahSantri() async {
    await buka(
      context,
      const SantriFormScreen(),
    );

    if (mounted) {
      _muatData();
    }
  }

  Future<void> _ubahSantri(Santri santri) async {
    await buka(
      context,
      SantriFormScreen(santri: santri),
    );

    if (mounted) {
      _muatData();
    }
  }

  Future<void> _hapusSantri(Santri santri) async {
    final yakin = await konfirmasi(
      context,
      'Hapus Santri',
      'Apakah kamu yakin ingin menghapus ${santri.nama}?',
    );

    if (!yakin || !mounted) return;

    try {
      await Db.instance.hapusSantri(santri.id!);

      if (!mounted) return;

      pesan(context, 'Data santri berhasil dihapus');
      _muatData();
    } catch (e) {
      if (!mounted) return;

      pesan(context, 'Gagal menghapus data santri');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _cari,
                decoration: InputDecoration(
                  hintText: 'Cari nama atau NIS santri',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    onPressed: () {
                      _cari.clear();
                      _muatData();
                    },
                    icon: const Icon(Icons.clear),
                  ),
                ),
                onChanged: (_) => _muatData(),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _kelasDipilih,
                decoration: const InputDecoration(
                  labelText: 'Filter kelas',
                ),
                items: [
                  const DropdownMenuItem<String>(
                    value: null,
                    child: Text('Semua kelas'),
                  ),
                  ..._kelas.map(
                        (kelas) => DropdownMenuItem<String>(
                      value: kelas,
                      child: Text(kelas),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _kelasDipilih = value;
                  });
                  _muatData();
                },
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _tambahSantri,
                  icon: const Icon(Icons.person_add),
                  label: const Text('Tambah Santri'),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _isiDaftar(),
        ),
      ],
    );
  }

  Widget _isiDaftar() {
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
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _muatData,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (_santri.isEmpty) {
      return const Kosong('Belum ada data santri.');
    }

    return RefreshIndicator(
      onRefresh: _muatData,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: _santri.length,
        itemBuilder: (context, index) {
          final santri = _santri[index];

          return Card(
            child: ListTile(
              leading: CircleAvatar(
                child: Text(
                  santri.nama.isNotEmpty
                      ? santri.nama[0].toUpperCase()
                      : '?',
                ),
              ),
              title: Text(santri.nama),
              subtitle: Text(
                'NIS: ${santri.nis}\nKelas: ${santri.kelas}',
              ),
              isThreeLine: true,
              trailing: PopupMenuButton<String>(
                onSelected: (pilihan) {
                  if (pilihan == 'edit') {
                    _ubahSantri(santri);
                  } else if (pilihan == 'hapus') {
                    _hapusSantri(santri);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit'),
                  ),
                  PopupMenuItem(
                    value: 'hapus',
                    child: Text('Hapus'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
