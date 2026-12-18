
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/db.dart';
import '../data/models.dart';
import '../providers/santri_provider.dart';
import 'common.dart';
import 'santri_detail_screen.dart';
import 'santri_form_screen.dart';
import 'rekap_massal_screen.dart';

class SantriTab extends StatefulWidget {
  const SantriTab({super.key});

  @override
  State<SantriTab> createState() => _SantriTabState();
}

class _SantriTabState extends State<SantriTab> {
  final _cari = TextEditingController();

  List<String> _kelas = [];
  String? _kelasDipilih;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _muatData();
    });
  }

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  Future<void> _muatData() async {
    try {
      final kelas = await Db.instance.daftarKelas();

      if (!mounted) return;

      setState(() {
        _kelas = kelas;

        if (_kelasDipilih != null &&
            !_kelas.contains(_kelasDipilih)) {
          _kelasDipilih = null;
        }
      });

      await context.read<SantriProvider>().muatSantri(
        cari: _cari.text.trim(),
        kelas: _kelasDipilih,
      );
    } catch (e) {
      if (!mounted) return;
      pesan(context, 'Gagal memuat data santri.');
    }
  }

  Future<void> _tambahSantri() async {
    await buka(context, const SantriFormScreen());

    if (mounted) {
      await _muatData();
    }
  }

  Future<void> _ubahSantri(Santri santri) async {
    await buka(
      context,
      SantriFormScreen(santri: santri),
    );

    if (mounted) {
      await _muatData();
    }
  }

  Future<void> _bukaDetail(Santri santri) async {
    await buka(
      context,
      SantriDetailScreen(santri: santri),
    );

    if (mounted) {
      await _muatData();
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
      await context.read<SantriProvider>().hapusSantri(
        santri.id!,
      );

      if (!mounted) return;

      pesan(context, 'Data santri berhasil dihapus');
    } catch (e) {
      if (!mounted) return;

      pesan(context, 'Gagal menghapus data santri');
    }
  }

  Future<void> _bukaRekapMassal() async {
    await buka(
      context,
      const RekapMassalScreen(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SantriProvider>();
    final santri = provider.daftarSantri;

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

              DropdownButtonFormField<String?>(
                initialValue: _kelasDipilih,
                decoration: const InputDecoration(
                  labelText: 'Filter kelas',
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Semua kelas'),
                  ),
                  ..._kelas.map(
                        (kelas) => DropdownMenuItem<String?>(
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

              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _bukaRekapMassal,
                  icon: const Icon(Icons.send),
                  label: const Text(
                    'Kirim Semua Rekap (15 Hari)',
                  ),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: _isiDaftar(provider, santri),
        ),
      ],
    );
  }

  Widget _isiDaftar(
      SantriProvider provider,
      List<Santri> santri,
      ) {
    if (provider.memuat) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (provider.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Gagal memuat data santri.'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _muatData,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (santri.isEmpty) {
      return const Kosong('Belum ada data santri.');
    }

    return RefreshIndicator(
      onRefresh: _muatData,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: santri.length,
        itemBuilder: (context, index) {
          final data = santri[index];

          return Card(
            child: ListTile(
              leading: CircleAvatar(
                child: Text(
                  data.nama.isNotEmpty
                      ? data.nama[0].toUpperCase()
                      : '?',
                ),
              ),
              title: Text(data.nama),
              subtitle: Text(
                'NIS: ${data.nis}\nKelas: ${data.kelas}',
              ),
              isThreeLine: true,
              onTap: () => _bukaDetail(data),
              trailing: PopupMenuButton<String>(
                onSelected: (pilihan) {
                  if (pilihan == 'edit') {
                    _ubahSantri(data);
                  } else if (pilihan == 'hapus') {
                    _hapusSantri(data);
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
