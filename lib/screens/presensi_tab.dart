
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
  DateTime _tanggal = DateTime.now();

  List<Santri> _santri = [];
  final Map<int, String> _status = {};

  bool _memuat = true;
  bool _menyimpan = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muatSantri();
  }

  Future<void> _muatSantri() async {
    setState(() {
      _memuat = true;
      _error = null;
    });

    try {
      final data = await Db.instance.daftarSantri();

      if (!mounted) return;

      setState(() {
        _santri = data;
        _status.clear();

        for (final santri in data) {
          if (santri.id != null) {
            _status[santri.id!] = 'Hadir';
          }
        }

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

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (hasil != null) {
      setState(() {
        _tanggal = hasil;
      });
    }
  }

  Future<void> _simpanPresensi() async {
    if (_menyimpan) return;

    if (_santri.isEmpty) {
      pesan(context, 'Belum ada data santri.');
      return;
    }

    setState(() => _menyimpan = true);

    try {
      for (final santri in _santri) {
        if (santri.id == null) continue;

        await Db.instance.simpanPresensi(
          santri.id!,
          isoDate(_tanggal),
          _status[santri.id!] ?? 'Hadir',
        );
      }

      if (!mounted) return;

      setState(() => _menyimpan = false);
      pesan(context, 'Presensi berhasil disimpan.');
    } catch (e) {
      if (!mounted) return;

      setState(() => _menyimpan = false);
      pesan(context, 'Gagal menyimpan presensi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: OutlinedButton.icon(
            onPressed: _pilihTanggal,
            icon: const Icon(Icons.calendar_month),
            label: Text(tanggalIndo(_tanggal)),
          ),
        ),
        Expanded(child: _isiDaftar()),
        if (!_memuat && _error == null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _menyimpan ? null : _simpanPresensi,
                icon: const Icon(Icons.save),
                label: Text(
                  _menyimpan ? 'Menyimpan...' : 'Simpan Presensi',
                ),
              ),
            ),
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
              onPressed: _muatSantri,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (_santri.isEmpty) {
      return const Kosong('Belum ada data santri.');
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _santri.length,
      itemBuilder: (context, index) {
        final santri = _santri[index];
        final id = santri.id!;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  santri.nama,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text('NIS: ${santri.nis} | Kelas: ${santri.kelas}'),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _status[id] ?? 'Hadir',
                  decoration: const InputDecoration(
                    labelText: 'Status Kehadiran',
                  ),
                  items: statusPresensi.map((status) {
                    return DropdownMenuItem(
                      value: status,
                      child: Text(status),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      _status[id] = value;
                    });
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
