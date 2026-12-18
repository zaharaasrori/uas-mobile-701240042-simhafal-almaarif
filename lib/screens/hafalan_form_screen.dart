
import 'package:flutter/material.dart';

import '../data/db.dart';
import '../data/models.dart';
import '../utils.dart';
import 'common.dart';

class HafalanFormScreen extends StatefulWidget {
  final Santri santri;
  final Hafalan? hafalan;

  const HafalanFormScreen({
    super.key,
    required this.santri,
    this.hafalan,
  });

  @override
  State<HafalanFormScreen> createState() =>
      _HafalanFormScreenState();
}

class _HafalanFormScreenState
    extends State<HafalanFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _surahController = TextEditingController();
  final _ayatAwalController = TextEditingController();
  final _ayatAkhirController = TextEditingController();
  final _catatanController = TextEditingController();

  DateTime _tanggal = DateTime.now();
  String _jenis = 'Baru';
  bool _menyimpan = false;

  bool get _modeEdit => widget.hafalan != null;

  @override
  void initState() {
    super.initState();

    final data = widget.hafalan;

    if (data != null) {
      _surahController.text = data.surah;
      _ayatAwalController.text = data.ayatAwal.toString();
      _ayatAkhirController.text = data.ayatAkhir.toString();
      _catatanController.text = data.catatan;
      _tanggal = DateTime.parse(data.tanggalSetor);
      _jenis = data.jenis;
    }
  }

  @override
  void dispose() {
    _surahController.dispose();
    _ayatAwalController.dispose();
    _ayatAkhirController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('id'),
    );

    if (hasil != null) {
      setState(() {
        _tanggal = hasil;
      });
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    final awal = int.parse(_ayatAwalController.text);
    final akhir = int.parse(_ayatAkhirController.text);

    if (akhir < awal) {
      pesan(context, 'Ayat akhir tidak boleh lebih kecil dari ayat awal');
      return;
    }

    setState(() {
      _menyimpan = true;
    });

    try {
      final data = Hafalan(
        id: widget.hafalan?.id,
        santriId: widget.santri.id!,
        tanggalSetor: isoDate(_tanggal),
        surah: _surahController.text.trim(),
        ayatAwal: awal,
        ayatAkhir: akhir,
        jenis: _jenis,
        catatan: _catatanController.text.trim(),
      );

      if (_modeEdit) {
        await Db.instance.ubahHafalan(data);
      } else {
        await Db.instance.tambahHafalan(data);
      }

      if (!mounted) return;

      pesan(
        context,
        _modeEdit
            ? 'Setoran hafalan berhasil diperbarui'
            : 'Setoran hafalan berhasil disimpan',
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      pesan(context, 'Gagal menyimpan hafalan: $e');
    } finally {
      if (mounted) {
        setState(() {
          _menyimpan = false;
        });
      }
    }
  }

  Future<void> _hapus() async {
    final data = widget.hafalan;
    if (data?.id == null) return;

    final yakin = await konfirmasi(
      context,
      'Hapus Setoran',
      'Apakah kamu yakin ingin menghapus setoran hafalan ini?',
    );

    if (!yakin || !mounted) return;

    try {
      await Db.instance.hapusHafalan(data!.id!);

      if (!mounted) return;

      pesan(context, 'Setoran hafalan berhasil dihapus');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      pesan(context, 'Gagal menghapus hafalan: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _modeEdit ? 'Edit Setoran Hafalan' : 'Tambah Setoran Hafalan',
        ),
        actions: [
          if (_modeEdit)
            IconButton(
              onPressed: _hapus,
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Hapus setoran',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.person),
                  ),
                  title: Text(widget.santri.nama),
                  subtitle: Text(
                    'NIS: ${widget.santri.nis} • Kelas ${widget.santri.kelas}',
                  ),
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Tanggal Setoran',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pilihTanggal,
                icon: const Icon(Icons.calendar_month),
                label: Text(tanggalIndo(_tanggal)),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _surahController,
                decoration: const InputDecoration(
                  labelText: 'Nama Surah',
                  hintText: 'Contoh: Al-Baqarah',
                  prefixIcon: Icon(Icons.menu_book),
                ),
                validator: (value) =>
                    wajib(value, 'Nama surah'),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _ayatAwalController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Ayat Awal',
                        hintText: '1',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Wajib diisi';
                        }

                        final angka = int.tryParse(value);
                        if (angka == null || angka < 1) {
                          return 'Ayat tidak valid';
                        }

                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _ayatAkhirController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Ayat Akhir',
                        hintText: '5',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Wajib diisi';
                        }

                        final angka = int.tryParse(value);
                        if (angka == null || angka < 1) {
                          return 'Ayat tidak valid';
                        }

                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _jenis,
                decoration: const InputDecoration(
                  labelText: 'Jenis Hafalan',
                  prefixIcon: Icon(Icons.bookmark_outline),
                ),
                items: jenisHafalan.map((jenis) {
                  return DropdownMenuItem(
                    value: jenis,
                    child: Text(jenis),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _jenis = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _catatanController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Catatan Ustaz',
                  hintText: 'Masukkan catatan atau penilaian hafalan...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed: _menyimpan ? null : _simpan,
                icon: _menyimpan
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.save),
                label: Text(
                  _menyimpan ? 'Menyimpan...' : 'Simpan Setoran',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
