
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/db.dart';
import '../data/models.dart';
import '../utils.dart';

class RekapMassalScreen extends StatefulWidget {
  const RekapMassalScreen({super.key});

  @override
  State<RekapMassalScreen> createState() => _RekapMassalScreenState();
}

class _PenerimaRekap {
  final Santri santri;
  final List<Hafalan> hafalan;
  final List<Map<String, Object?>> presensi;

  _PenerimaRekap({
    required this.santri,
    required this.hafalan,
    required this.presensi,
  });
}

class _RekapMassalScreenState extends State<RekapMassalScreen> {
  List<_PenerimaRekap> _penerima = [];
  int _indeks = 0;
  int _nomorTidakValid = 0;

  bool _memuat = true;
  bool _membukaWa = false;
  bool _sudahDibuka = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muatRekap();
  }

  String _formatNomorWa(String nomor) {
    String hasil = nomor.replaceAll(RegExp(r'[^0-9]'), '');

    if (hasil.startsWith('0')) {
      hasil = '62${hasil.substring(1)}';
    } else if (hasil.startsWith('8')) {
      hasil = '62$hasil';
    }

    return hasil;
  }

  Future<void> _muatRekap() async {
    try {
      final semuaSantri = await Db.instance.daftarSantri();

      final sekarang = DateTime.now();
      final batas = sekarang.subtract(const Duration(days: 15));

      final dariTanggal = batas.toIso8601String().split('T').first;
      final sampaiTanggal = sekarang.toIso8601String().split('T').first;

      final daftar = <_PenerimaRekap>[];
      int nomorTidakValid = 0;

      for (final santri in semuaSantri) {
        final nomor = _formatNomorWa(santri.noWaOrtu);

        if (nomor.length < 10 || nomor.length > 15) {
          nomorTidakValid++;
          continue;
        }

        // Mengambil riwayat hafalan 15 hari terakhir.
        final semuaHafalan =
            await Db.instance.riwayatHafalan(santri.id!);

        final laporanHafalan = semuaHafalan.where((h) {
          final tanggal = DateTime.tryParse(h.tanggalSetor);

          return tanggal != null &&
              !tanggal.isBefore(batas) &&
              !tanggal.isAfter(sekarang);
        }).toList();

        // Mengambil riwayat presensi 15 hari terakhir.
        final laporanPresensi = await Db.instance.riwayatPresensi(
          santri.id!,
          dariTanggal: dariTanggal,
          sampaiTanggal: sampaiTanggal,
        );

        daftar.add(
          _PenerimaRekap(
            santri: santri,
            hafalan: laporanHafalan,
            presensi: laporanPresensi,
          ),
        );
      }

      if (!mounted) return;

      setState(() {
        _penerima = daftar;
        _nomorTidakValid = nomorTidakValid;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Gagal menyiapkan rekap: $e';
        _memuat = false;
      });
    }
  }

  String _buatPesan(_PenerimaRekap data) {
    final santri = data.santri;
    final laporanHafalan = data.hafalan;
    final laporanPresensi = data.presensi;

    final buffer = StringBuffer();

    buffer.writeln('Assalamu’alaikum warahmatullahi wabarakatuh.');
    buffer.writeln();
    buffer.writeln('Yth. Orang Tua/Wali dari ${santri.nama},');
    buffer.writeln();
    buffer.writeln('Berikut laporan perkembangan santri:');
    buffer.writeln();
    buffer.writeln('Nama: ${santri.nama}');
    buffer.writeln('NIS: ${santri.nis}');
    buffer.writeln('Kelas: ${santri.kelas}');
    buffer.writeln('Periode: 15 hari terakhir');
    buffer.writeln();

    // REKAP PRESENSI
    buffer.writeln('==== REKAP PRESENSI ====');
    buffer.writeln('Jumlah catatan presensi: ${laporanPresensi.length}');

    if (laporanPresensi.isEmpty) {
      buffer.writeln(
        'Belum terdapat catatan presensi dalam periode ini.',
      );
    } else {
      int hadir = 0;
      int izin = 0;
      int sakit = 0;
      int alfa = 0;

      for (final p in laporanPresensi) {
        switch (p['status']) {
          case 'Hadir':
            hadir++;
            break;
          case 'Izin':
            izin++;
            break;
          case 'Sakit':
            sakit++;
            break;
          case 'Alfa':
            alfa++;
            break;
        }
      }

      buffer.writeln('Hadir: $hadir hari');
      buffer.writeln('Izin: $izin hari');
      buffer.writeln('Sakit: $sakit hari');
      buffer.writeln('Alfa: $alfa hari');
      buffer.writeln();
      buffer.writeln('Rincian presensi:');

      for (var i = 0; i < laporanPresensi.length; i++) {
        final p = laporanPresensi[i];
        final tanggal = p['tanggal'] as String;
        final status = p['status'] as String;

        buffer.writeln(
          '${i + 1}. ${tanggalIndoIso(tanggal)} - $status',
        );
      }
    }

    buffer.writeln();

    // REKAP HAFALAN
    buffer.writeln('==== REKAP HAFALAN ====');
    buffer.writeln('Jumlah setoran: ${laporanHafalan.length} kali');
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
          '${i + 1}. ${h.surah}, ayat ${h.ayatAwal}-${h.ayatAkhir}',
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

    return buffer.toString();
  }

  Future<void> _bukaWhatsApp() async {
    if (_penerima.isEmpty || _membukaWa) return;

    final data = _penerima[_indeks];
    final nomor = _formatNomorWa(data.santri.noWaOrtu);

    setState(() {
      _membukaWa = true;
    });

    try {
      final uri = Uri.https(
        'wa.me',
        '/$nomor',
        {'text': _buatPesan(data)},
      );

      final berhasil = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!mounted) return;

      if (berhasil) {
        setState(() {
          _sudahDibuka = true;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('WhatsApp tidak dapat dibuka.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal membuka WhatsApp.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _membukaWa = false;
        });
      }
    }
  }

  void _berikutnya() {
    if (_indeks < _penerima.length - 1) {
      setState(() {
        _indeks++;
        _sudahDibuka = false;
      });
    } else {
      setState(() {
        _indeks = _penerima.length;
        _sudahDibuka = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rekap Hafalan Massal'),
      ),
      body: _isiHalaman(),
    );
  }

  Widget _isiHalaman() {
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
              onPressed: () {
                setState(() {
                  _memuat = true;
                  _error = null;
                });
                _muatRekap();
              },
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (_penerima.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.people_outline, size: 52),
              const SizedBox(height: 12),
              const Text(
                'Belum ada orang tua dengan nomor WhatsApp valid.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text('Nomor tidak valid: $_nomorTidakValid'),
            ],
          ),
        ),
      );
    }

    if (_indeks >= _penerima.length) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Colors.green,
                size: 64,
              ),
              const SizedBox(height: 16),
              const Text(
                'Antrean rekap selesai!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${_penerima.length} pesan telah dibuka di WhatsApp.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Pastikan semua pesan sudah benar-benar dikirim.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Kembali ke Data Santri'),
              ),
            ],
          ),
        ),
      );
    }

    final data = _penerima[_indeks];
    final santri = data.santri;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Progres Pengiriman',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: (_indeks + 1) / _penerima.length,
                ),
                const SizedBox(height: 8),
                Text(
                  'Penerima ${_indeks + 1} dari ${_penerima.length}',
                ),
                if (_nomorTidakValid > 0)
                  Text(
                    '$_nomorTidakValid santri dilewati karena nomor WhatsApp tidak valid.',
                    style: const TextStyle(fontSize: 12),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Penerima Rekap',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  santri.nama,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text('NIS: ${santri.nis}'),
                Text('Kelas: ${santri.kelas}'),
                Text('WhatsApp orang tua: ${santri.noWaOrtu}'),
                const Divider(height: 24),
                Text('Jumlah presensi: ${data.presensi.length} catatan'),
                Text('Jumlah setoran: ${data.hafalan.length} kali'),
                const Text('Periode: 15 hari terakhir'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _membukaWa ? null : _bukaWhatsApp,
          icon: _membukaWa
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Icon(Icons.chat),
          label: Text(
            _membukaWa
                ? 'Membuka WhatsApp...'
                : 'Buka WhatsApp dan Siapkan Rekap',
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _sudahDibuka ? _berikutnya : null,
          icon: const Icon(Icons.arrow_forward),
          label: Text(
            _indeks == _penerima.length - 1
                ? 'Selesai'
                : 'Sudah Dikirim, Berikutnya',
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Catatan: Setelah WhatsApp terbuka, tekan tombol Kirim di WhatsApp. '
          'Kembali ke aplikasi ini setelah selesai, lalu tekan '
          '"Sudah Dikirim, Berikutnya".',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}
