
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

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
  List<Map<String, Object?>> _presensi = [];

  bool _memuat = true;
  String? _error;
  bool _mengirimWa = false;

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

      final sekarang = DateTime.now();
      final batas = sekarang.subtract(
        const Duration(days: 15),
      );

      final dariTanggal =
          '${batas.year.toString().padLeft(4, '0')}-'
          '${batas.month.toString().padLeft(2, '0')}-'
          '${batas.day.toString().padLeft(2, '0')}';

      final sampaiTanggal =
          '${sekarang.year.toString().padLeft(4, '0')}-'
          '${sekarang.month.toString().padLeft(2, '0')}-'
          '${sekarang.day.toString().padLeft(2, '0')}';

      final presensi = await Db.instance.riwayatPresensi(
        _santri.id!,
        dariTanggal: dariTanggal,
        sampaiTanggal: sampaiTanggal,
      );

      if (!mounted) return;

      setState(() {
        _santri = semua.firstWhere(
              (s) => s.id == _santri.id,
          orElse: () => _santri,
        );

        _hafalan = hafalan;
        _presensi = presensi;
        _memuat = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Gagal memuat riwayat santri.';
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

    if (!ya || !mounted) return;

    await Db.instance.hapusSantri(_santri.id!);

    if (mounted) {
      Navigator.pop(context);
    }
  }

  String _formatNomorWa(String nomor) {
    String hasil = nomor.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    if (hasil.startsWith('0')) {
      hasil = '62${hasil.substring(1)}';
    } else if (hasil.startsWith('8')) {
      hasil = '62$hasil';
    }

    return hasil;
  }

  Future<void> _kirimLaporanWa() async {
    if (_mengirimWa) return;

    final nomor = _formatNomorWa(_santri.noWaOrtu);

    if (nomor.length < 10 || nomor.length > 15) {
      pesan(context, 'Nomor WhatsApp orang tua tidak valid.');
      return;
    }

    setState(() {
      _mengirimWa = true;
    });

    try {
      final sekarang = DateTime.now();
      final batas = sekarang.subtract(
        const Duration(days: 15),
      );

      final laporanHafalan = (_hafalan ?? []).where((h) {
        final tanggal = DateTime.tryParse(h.tanggalSetor);

        return tanggal != null &&
            !tanggal.isBefore(batas) &&
            !tanggal.isAfter(sekarang);
      }).toList();

      final jumlahHadir = _presensi
          .where((p) => p['status'] == 'Hadir')
          .length;

      final jumlahIzin = _presensi
          .where((p) => p['status'] == 'Izin')
          .length;

      final jumlahSakit = _presensi
          .where((p) => p['status'] == 'Sakit')
          .length;

      final jumlahAlfa = _presensi
          .where((p) => p['status'] == 'Alfa')
          .length;

      final buffer = StringBuffer();

      buffer.writeln(
        'Assalamu’alaikum warahmatullahi wabarakatuh.',
      );
      buffer.writeln();

      buffer.writeln(
        'Yth. Orang Tua/Wali dari ${_santri.nama},',
      );
      buffer.writeln();

      buffer.writeln(
        'Berikut laporan perkembangan santri SIMAHFAL Al-Ma’arif.',
      );
      buffer.writeln();

      buffer.writeln('IDENTITAS SANTRI');
      buffer.writeln('Nama: ${_santri.nama}');
      buffer.writeln('NIS: ${_santri.nis}');
      buffer.writeln('Kelas: ${_santri.kelas}');
      buffer.writeln('Periode: 15 hari terakhir');
      buffer.writeln();

      buffer.writeln('REKAP PRESENSI');
      buffer.writeln('Hadir: $jumlahHadir kali');
      buffer.writeln('Izin: $jumlahIzin kali');
      buffer.writeln('Sakit: $jumlahSakit kali');
      buffer.writeln('Alfa: $jumlahAlfa kali');
      buffer.writeln(
        'Total tercatat: ${_presensi.length} hari',
      );
      buffer.writeln();

      buffer.writeln('REKAP HAFALAN');
      buffer.writeln(
        'Jumlah setoran: ${laporanHafalan.length} kali',
      );
      buffer.writeln();

      if (laporanHafalan.isEmpty) {
        buffer.writeln(
          'Belum terdapat catatan setoran hafalan dalam periode ini.',
        );
      } else {
        buffer.writeln('Rincian hafalan:');

        for (var i = 0; i < laporanHafalan.length; i++) {
          final h = laporanHafalan[i];

          buffer.writeln(
            '${i + 1}. ${h.surah}, ayat '
                '${h.ayatAwal}-${h.ayatAkhir}',
          );

          buffer.writeln(
            '   Tanggal: ${tanggalIndoIso(h.tanggalSetor)}',
          );

          buffer.writeln('   Jenis: ${h.jenis}');

          if (h.catatan.trim().isNotEmpty) {
            buffer.writeln('   Catatan: ${h.catatan}');
          }
        }
      }

      buffer.writeln();
      buffer.writeln(
        'Terima kasih atas perhatian dan dukungannya dalam mendampingi pendidikan santri.',
      );
      buffer.writeln();
      buffer.writeln(
        'Wassalamu’alaikum warahmatullahi wabarakatuh.',
      );
      buffer.writeln();
      buffer.writeln('SIMAHFAL Al-Ma’arif');

      final uri = Uri.https(
        'wa.me',
        '/$nomor',
        {'text': buffer.toString()},
      );

      final berhasil = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!mounted) return;

      if (!berhasil) {
        pesan(context, 'WhatsApp tidak dapat dibuka.');
      }
    } catch (e) {
      if (!mounted) return;
      pesan(context, 'Gagal menyiapkan laporan WhatsApp.');
    } finally {
      if (mounted) {
        setState(() {
          _mengirimWa = false;
        });
      }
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

          const SizedBox(height: 8),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.chat),
                label: Text(
                  _mengirimWa
                      ? 'Membuka WhatsApp...'
                      : 'Kirim Laporan Presensi & Hafalan',
                ),
                onPressed:
                _mengirimWa ? null : _kirimLaporanWa,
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
