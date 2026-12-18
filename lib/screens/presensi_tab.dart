
import 'package:flutter/material.dart';

import '../data/db.dart';
import '../data/models.dart';
import '../utils.dart';
import 'common.dart';

class PresensiTab extends StatefulWidget {
  const PresensiTab({super.key});

  @override
  State<PresensiTab> createState() => _PresensiTabState();
}

class _PresensiTabState extends State<PresensiTab> {
  DateTime _hari = DateTime.now();

  List<String> _semuaKelas = [];
  String? _kelas;

  List<Santri> _santri = [];
  Map<int, String> _status = {};

  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _error = null;
    });

    try {
      final kelas = await Db.instance.daftarKelas();
      final santri = await Db.instance.daftarSantri(
        kelas: _kelas,
      );
      final rows = await Db.instance.daftarPresensi(
        isoDate(_hari),
      );

      final idSantri = santri.map((s) => s.id).toSet();

      final statusTersimpan = <int, String>{
        for (final row in rows)
          if (idSantri.contains(row['santri_id'] as int))
            row['santri_id'] as int: row['status'] as String,
      };

      if (!mounted) return;

      setState(() {
        _semuaKelas = kelas;
        _santri = santri;
        _status = statusTersimpan;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _memuat = false;
      });
    }
  }

  Future<void> _pilihTanggal() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: _hari,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (tanggal == null) return;

    setState(() {
      _hari = tanggal;
    });

    await _muat();
  }

  Future<void> _simpan() async {
    if (_santri.isEmpty) {
      pesan(context, 'Belum ada data santri.');
      return;
    }

    if (_status.isEmpty) {
      pesan(context, 'Pilih status presensi terlebih dahulu.');
      return;
    }

    try {
      for (final santri in _santri) {
        final status = _status[santri.id];

        if (status != null) {
          await Db.instance.simpanPresensi(
            santri.id!,
            isoDate(_hari),
            status,
          );
        }
      }

      if (!mounted) return;

      pesan(context, 'Presensi berhasil disimpan.');
    } catch (e) {
      if (!mounted) return;
      pesan(context, 'Gagal menyimpan presensi: $e');
    }
  }

  void _isiSemuaHadir() {
    setState(() {
      for (final santri in _santri) {
        _status[santri.id!] = 'Hadir';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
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
            const Text('Gagal memuat data presensi.'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _muat,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (_semuaKelas.isEmpty) {
      return const Kosong(
        'Belum ada data santri. Tambahkan santri terlebih dahulu.',
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                onPressed: _pilihTanggal,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  'Tanggal: ${tanggalIndo(_hari)}',
                ),
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String?>(
                initialValue: _kelas,
                decoration: const InputDecoration(
                  labelText: 'Filter Kelas',
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Semua Kelas'),
                  ),
                  ..._semuaKelas.map(
                        (kelas) => DropdownMenuItem<String?>(
                      value: kelas,
                      child: Text('Kelas $kelas'),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _kelas = value;
                  });
                  _muat();
                },
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Jumlah santri: ${_santri.length}',
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _isiSemuaHadir,
                    icon: const Icon(Icons.done_all),
                    label: const Text('Isi Semua Hadir'),
                  ),
                ],
              ),
            ],
          ),
        ),

        Expanded(
          child: _santri.isEmpty
              ? const Kosong('Belum ada santri di kelas ini.')
              : ListView.builder(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
            ),
            itemCount: _santri.length,
            itemBuilder: (context, index) {
              final santri = _santri[index];

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        santri.nama,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'NIS: ${santri.nis} | Kelas: ${santri.kelas}',
                      ),
                      const SizedBox(height: 10),

                      Wrap(
                        spacing: 8,
                        children: [
                          for (final status in statusPresensi)
                            ChoiceChip(
                              label: Text(status),
                              selected:
                              _status[santri.id] == status,
                              onSelected: (_) {
                                setState(() {
                                  _status[santri.id!] = status;
                                });
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _santri.isEmpty ? null : _simpan,
              icon: const Icon(Icons.save),
              label: const Text('Simpan Presensi'),
            ),
          ),
        ),
      ],
    );
  }
}
