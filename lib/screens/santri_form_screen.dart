
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models.dart';
import '../providers/santri_provider.dart';
import '../utils.dart';
import 'common.dart';

class SantriFormScreen extends StatefulWidget {
  final Santri? santri;

  const SantriFormScreen({
    super.key,
    this.santri,
  });

  @override
  State<SantriFormScreen> createState() =>
      _SantriFormScreenState();
}

class _SantriFormScreenState extends State<SantriFormScreen> {
  final _form = GlobalKey<FormState>();

  final _nis = TextEditingController();
  final _nama = TextEditingController();
  final _kelas = TextEditingController();
  final _wa = TextEditingController();
  final _alamat = TextEditingController();

  bool _proses = false;

  bool get _modeEdit => widget.santri != null;

  @override
  void initState() {
    super.initState();

    final s = widget.santri;

    if (s != null) {
      _nis.text = s.nis;
      _nama.text = s.nama;
      _kelas.text = s.kelas;
      _wa.text = s.noWaOrtu;
      _alamat.text = s.alamat;
    }
  }

  @override
  void dispose() {
    _nis.dispose();
    _nama.dispose();
    _kelas.dispose();
    _wa.dispose();
    _alamat.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_proses || !_form.currentState!.validate()) {
      return;
    }

    setState(() {
      _proses = true;
    });

    final santri = Santri(
      id: widget.santri?.id,
      nis: _nis.text.trim(),
      nama: _nama.text.trim(),
      kelas: _kelas.text.trim(),
      noWaOrtu: normalisasiWa(_wa.text),
      alamat: _alamat.text.trim(),
      fotoPath: widget.santri?.fotoPath,
    );

    try {
      final provider = context.read<SantriProvider>();

      if (_modeEdit) {
        await provider.ubahSantri(santri);
      } else {
        await provider.tambahSantri(santri);
      }

      if (!mounted) return;

      pesan(
        context,
        _modeEdit
            ? 'Data santri berhasil diperbarui'
            : 'Data santri berhasil ditambahkan',
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _proses = false;
      });

      pesan(
        context,
        'Gagal menyimpan data. Periksa NIS dan coba lagi.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _modeEdit ? 'Edit Santri' : 'Tambah Santri',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nis,
                decoration: const InputDecoration(
                  labelText: 'NIS',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (v) => wajib(v, 'NIS'),
              ),

              const SizedBox(height: 14),

              TextFormField(
                controller: _nama,
                decoration: const InputDecoration(
                  labelText: 'Nama Santri',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) => wajib(v, 'Nama santri'),
              ),

              const SizedBox(height: 14),

              TextFormField(
                controller: _kelas,
                decoration: const InputDecoration(
                  labelText: 'Kelas',
                  prefixIcon: Icon(Icons.class_outlined),
                ),
                validator: (v) => wajib(v, 'Kelas'),
              ),

              const SizedBox(height: 14),

              TextFormField(
                controller: _wa,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'No. WhatsApp Orang Tua',
                  hintText: '081234567890',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: validasiWa,
              ),

              const SizedBox(height: 14),

              TextFormField(
                controller: _alamat,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Alamat',
                  prefixIcon: Icon(Icons.home_outlined),
                  alignLabelWithHint: true,
                ),
                validator: (v) => wajib(v, 'Alamat'),
              ),

              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed: _proses ? null : _simpan,
                icon: _proses
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  _proses ? 'Menyimpan...' : 'Simpan Data',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
