
import 'package:flutter/material.dart';

import '../data/db.dart';
import '../data/models.dart';
import 'common.dart';

class TugasFormScreen extends StatefulWidget {
  final TugasRumah? tugas;

  const TugasFormScreen({
    super.key,
    this.tugas,
  });

  @override
  State<TugasFormScreen> createState() => _TugasFormScreenState();
}

class _TugasFormScreenState extends State<TugasFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _instruksiController = TextEditingController();
  final _surahController = TextEditingController();

  List<Santri> _daftarSantri = [];
  int? _santriId;
  DateTime _batasWaktu = DateTime.now().add(
    const Duration(days: 7),
  );

  String _status = 'Belum';
  bool _memuat = true;
  bool _menyimpan = false;

  bool get _modeEdit => widget.tugas != null;

  @override
  void initState() {
    super.initState();

    final tugas = widget.tugas;

    if (tugas != null) {
      _instruksiController.text = tugas.instruksi;
      _surahController.text = tugas.surahTarget;
      _santriId = tugas.santriId;
      _batasWaktu = DateTime.parse(tugas.batasWaktu);
      _status = tugas.status;
    }

    _muatSantri();
  }

  @override
  void dispose() {
    _instruksiController.dispose();
    _surahController.dispose();
    super.dispose();
  }

  Future<void> _muatSantri() async {
    try {
      final data = await Db.instance.daftarSantri();

      if (!mounted) return;

      setState(() {
        _daftarSantri = data;

        if (_santriId == null && data.isNotEmpty) {
          _santriId = data.first.id;
        }

        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _memuat = false;
      });

      pesan(context, 'Gagal memuat data santri: $e');
    }
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _batasWaktu,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (hasil != null) {
      setState(() {
        _batasWaktu = hasil;
      });
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    if (_santriId == null) {
      pesan(context, 'Pilih santri terlebih dahulu');
      return;
    }

    setState(() {
      _menyimpan = true;
    });

    try {
      final tugas = TugasRumah(
        id: widget.tugas?.id,
        santriId: _santriId!,
        instruksi: _instruksiController.text.trim(),
        surahTarget: _surahController.text.trim(),
        batasWaktu:
        '${_batasWaktu.year.toString().padLeft(4, '0')}-'
            '${_batasWaktu.month.toString().padLeft(2, '0')}-'
            '${_batasWaktu.day.toString().padLeft(2, '0')}',
        status: _status,
      );

      if (_modeEdit) {
        await Db.instance.ubahTugasRumah(tugas);
      } else {
        await Db.instance.tambahTugasRumah(tugas);
      }

      if (!mounted) return;

      pesan(
        context,
        _modeEdit
            ? 'Tugas berhasil diperbarui'
            : 'Tugas berhasil ditambahkan',
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      pesan(context, 'Gagal menyimpan tugas: $e');
    } finally {
      if (mounted) {
        setState(() {
          _menyimpan = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _modeEdit ? 'Edit Tugas Rumah' : 'Tambah Tugas Rumah',
        ),
      ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : _daftarSantri.isEmpty
          ? const Center(
        child: Text(
          'Belum ada data santri. Tambahkan santri terlebih dahulu.',
          textAlign: TextAlign.center,
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<int>(
                initialValue: _santriId,
                decoration: const InputDecoration(
                  labelText: 'Pilih Santri',
                  prefixIcon: Icon(Icons.person),
                ),
                items: _daftarSantri.map((santri) {
                  return DropdownMenuItem<int>(
                    value: santri.id,
                    child: Text(
                      '${santri.nama} - ${santri.kelas}',
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _santriId = value;
                  });
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _instruksiController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Instruksi Tugas',
                  hintText: 'Contoh: Hafalkan ayat 1-10',
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Instruksi tugas wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _surahController,
                decoration: const InputDecoration(
                  labelText: 'Surah Target (Opsional)',
                  hintText: 'Contoh: Al-Baqarah',
                  prefixIcon: Icon(Icons.menu_book),
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Batas Waktu',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pilihTanggal,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  '${_batasWaktu.day}/'
                      '${_batasWaktu.month}/'
                      '${_batasWaktu.year}',
                ),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: const InputDecoration(
                  labelText: 'Status Tugas',
                  prefixIcon: Icon(Icons.flag),
                ),
                items: statusTugas.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _status = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed: _menyimpan ? null : _simpan,
                icon: _menyimpan
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.save),
                label: Text(
                  _menyimpan
                      ? 'Menyimpan...'
                      : 'Simpan Tugas',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
