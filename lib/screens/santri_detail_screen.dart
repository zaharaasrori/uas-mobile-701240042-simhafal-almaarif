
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

  // MENYESUAIKAN NOMOR WHATSAPP INDONESIA
  String _formatNomorWa(String nomor) {
    String hasil = nomor.replaceAll(RegExp(r'[^0-9]'), '');

    if (hasil.startsWith('0')) {
      hasil = '62${hasil.substring(1)}';
    } else if (hasil.startsWith('8')) {
      hasil = '62$hasil';
    }

    return hasil;
  }

  // MENGIRIM LAPORAN HAFALAN MELALUI WHATSAPP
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
      final batas = sekarang.subtract(const Duration(days: 15));

      final semuaHafalan = _hafalan ?? [];

      final laporan = semuaHafalan.where((h) {
        final tanggal = DateTime.tryParse(h.tanggalSetor);
        return tanggal != null &&
            !tanggal.isBefore(batas) &&
            !tanggal.isAfter(sekarang);
      }).toList();

      final buffer = StringBuffer();

      buffer.writeln('Assalamu’alaikum warahmatullahi wabarakatuh.');
      buffer.writeln();
      buffer.writeln('Yth. Orang Tua/Wali dari ${_santri.nama},');
      buffer.writeln();
      buffer.writeln('Berikut laporan perkembangan hafalan santri:');
      buffer.writeln();
      buffer.writeln('Nama: ${_santri.nama}');
      buffer.writeln('NIS: ${_santri.nis}');
      buffer.writeln('Kelas: ${_santri.kelas}');
      buffer.writeln('Periode: 15 hari terakhir');
      buffer.writeln('Jumlah setoran: ${laporan.length} kali');
      buffer.writeln();

      if (laporan.isEmpty) {
        buffer.writeln(
          'Belum terdapat catatan setoran hafalan dalam periode ini.',
        );
      } else {
        buffer.writeln('Rincian hafalan:');

        for (var i = 0; i < laporan.length; i++) {
          final h = laporan[i];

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
      buffer.writeln('Terima kasih atas perhatian dan dukungannya.');
      buffer.writeln('Wassalamu’alaikum warahmatullahi wabarakatuh.');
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
      pesan(context, 'Gagal membuka WhatsApp.');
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

          // TOMBOL TAMBAH SETORAN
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

          // TOMBOL WHATSAPP
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.chat),
                label: Text(
                  _mengirimWa
                      ? 'Membuka WhatsApp...'
                      : 'Kirim Laporan Hafalan via WhatsApp',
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
