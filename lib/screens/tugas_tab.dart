
import 'package:flutter/material.dart';

import '../data/db.dart';
import '../data/models.dart';
import '../utils.dart';
import 'common.dart';

class TugasTab extends StatefulWidget {
  const TugasTab({super.key});

  @override
  State<TugasTab> createState() => _TugasTabState();
}

class _TugasTabState extends State<TugasTab> {
  List<TugasRumah> _tugas = [];
  List<Santri> _santri = [];

  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    setState(() {
      _memuat = true;
      _error = null;
    });

    try {
      final santri = await Db.instance.daftarSantri();
      final tugas = await Db.instance.daftarTugasRumah();

      if (!mounted) return;

      setState(() {
        _santri = santri;
        _tugas = tugas;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Gagal memuat data tugas.';
        _memuat = false;
      });
    }
  }

  Future<void> _tambahTugas() async {
    if (_santri.isEmpty) {
      pesan(context, 'Tambahkan data santri terlebih dahulu.');
      return;
    }

    final form = await showDialog<_FormTugas>(
      context: context,
      builder: (context) => _DialogTugas(santri: _santri),
    );

    if (form == null) return;

    try {
      final tugas = TugasRumah(
        santriId: form.santriId,
        instruksi: form.instruksi,
        surahTarget: form.surah,
        batasWaktu: isoDate(form.batasWaktu),
        status: 'Belum',
      );

      await Db.instance.tambahTugasRumah(tugas);

      if (!mounted) return;

      pesan(context, 'Tugas berhasil ditambahkan.');
      _muatData();
    } catch (e) {
      if (!mounted) return;
      pesan(context, 'Gagal menambahkan tugas.');
    }
  }

  Future<void> _ubahStatus(
      TugasRumah tugas,
      String status,
      ) async {
    try {
      await Db.instance.ubahStatusTugas(
        tugas.id!,
        status,
      );

      _muatData();
    } catch (e) {
      if (!mounted) return;
      pesan(context, 'Gagal mengubah status tugas.');
    }
  }

  Future<void> _hapusTugas(TugasRumah tugas) async {
    final yakin = await konfirmasi(
      context,
      'Hapus Tugas',
      'Hapus tugas "${tugas.instruksi}"?',
    );

    if (!yakin) return;

    try {
      await Db.instance.hapusTugasRumah(tugas.id!);

      if (!mounted) return;

      pesan(context, 'Tugas berhasil dihapus.');
      _muatData();
    } catch (e) {
      if (!mounted) return;
      pesan(context, 'Gagal menghapus tugas.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _tambahTugas,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Tugas'),
            ),
          ),
        ),
        Expanded(child: _isiDaftar()),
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

    if (_tugas.isEmpty) {
      return const Kosong('Belum ada tugas rumah.');
    }

    return RefreshIndicator(
      onRefresh: _muatData,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _tugas.length,
        itemBuilder: (context, index) {
          final tugas = _tugas[index];

          final namaSantri = tugas.namaSantri ?? '';

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          namaSantri.isEmpty
                              ? 'Santri'
                              : namaSantri,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium,
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (pilihan) {
                          if (pilihan == 'hapus') {
                            _hapusTugas(tugas);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'hapus',
                            child: Text('Hapus tugas'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Text(tugas.instruksi),
                  if (tugas.surahTarget.isNotEmpty)
                    Text('Target: ${tugas.surahTarget}'),
                  const SizedBox(height: 6),
                  Text(
                    'Batas waktu: '
                        '${tanggalIndoIso(tugas.batasWaktu)}',
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: tugas.status,
                    decoration: const InputDecoration(
                      labelText: 'Status tugas',
                    ),
                    items: statusTugas.map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status),
                      );
                    }).toList(),
                    onChanged: (status) {
                      if (status != null) {
                        _ubahStatus(tugas, status);
                      }
                    },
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

class _FormTugas {
  final int santriId;
  final String instruksi;
  final String surah;
  final DateTime batasWaktu;

  const _FormTugas({
    required this.santriId,
    required this.instruksi,
    required this.surah,
    required this.batasWaktu,
  });
}

class _DialogTugas extends StatefulWidget {
  final List<Santri> santri;

  const _DialogTugas({
    required this.santri,
  });

  @override
  State<_DialogTugas> createState() => _DialogTugasState();
}

class _DialogTugasState extends State<_DialogTugas> {
  final _form = GlobalKey<FormState>();
  final _instruksi = TextEditingController();
  final _surah = TextEditingController();

  int? _santriId;

  DateTime _batasWaktu = DateTime.now().add(
    const Duration(days: 1),
  );

  @override
  void initState() {
    super.initState();
    _santriId = widget.santri.first.id;
  }

  @override
  void dispose() {
    _instruksi.dispose();
    _surah.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: _batasWaktu,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (tanggal != null) {
      setState(() {
        _batasWaktu = tanggal;
      });
    }
  }

  void _simpan() {
    if (!_form.currentState!.validate() ||
        _santriId == null) {
      return;
    }

    Navigator.pop(
      context,
      _FormTugas(
        santriId: _santriId!,
        instruksi: _instruksi.text.trim(),
        surah: _surah.text.trim(),
        batasWaktu: _batasWaktu,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Tugas Rumah'),
      content: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                initialValue: _santriId,
                decoration: const InputDecoration(
                  labelText: 'Pilih Santri',
                ),
                items: widget.santri.map((santri) {
                  return DropdownMenuItem(
                    value: santri.id,
                    child: Text(santri.nama),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _santriId = value;
                  });
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _instruksi,
                decoration: const InputDecoration(
                  labelText: 'Instruksi Tugas',
                ),
                maxLines: 2,
                validator: (value) =>
                    wajib(value, 'Instruksi'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _surah,
                decoration: const InputDecoration(
                  labelText: 'Surah Target',
                  hintText: 'Contoh: Al-Baqarah',
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pilihTanggal,
                icon: const Icon(Icons.calendar_month),
                label: Text(tanggalIndo(_batasWaktu)),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _simpan,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
