
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/db.dart';
import '../data/models.dart';
import 'common.dart';
import 'tugas_form_screen.dart';

class TugasTab extends StatefulWidget {
  const TugasTab({super.key});

  @override
  State<TugasTab> createState() => _TugasTabState();
}

class _TugasTabState extends State<TugasTab> {
  List<TugasRumah> _tugas = [];
  bool _memuat = true;
  String? _error;
  final Set<int> _sedangMengirim = {};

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
      final data = await Db.instance.daftarTugasRumah();

      if (!mounted) return;

      setState(() {
        _tugas = data;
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

  Future<void> _bukaForm({TugasRumah? tugas}) async {
    final hasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => TugasFormScreen(tugas: tugas),
      ),
    );

    if (hasil == true && mounted) {
      _muatData();
    }
  }

  Future<void> _ubahStatus(
      TugasRumah tugas,
      String status,
      ) async {
    if (tugas.id == null) return;

    try {
      await Db.instance.ubahStatusTugas(tugas.id!, status);

      if (!mounted) return;

      pesan(context, 'Status tugas berhasil diubah.');
      _muatData();
    } catch (e) {
      if (!mounted) return;
      pesan(context, 'Gagal mengubah status tugas.');
    }
  }

  Future<void> _hapusTugas(TugasRumah tugas) async {
    if (tugas.id == null) return;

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

  // MENGIRIM TUGAS KEPADA ORANG TUA MELALUI WHATSAPP
  Future<void> _kirimTugasKeOrtu(TugasRumah tugas) async {
    final id = tugas.id ?? tugas.santriId;

    if (_sedangMengirim.contains(id)) return;

    setState(() {
      _sedangMengirim.add(id);
    });

    try {
      // Mengambil data santri berdasarkan ID tugas.
      final daftarSantri = await Db.instance.daftarSantri();

      Santri? santri;

      for (final item in daftarSantri) {
        if (item.id == tugas.santriId) {
          santri = item;
          break;
        }
      }

      if (!mounted) return;

      if (santri == null) {
        pesan(context, 'Data santri tidak ditemukan.');
        return;
      }

      // Mengambil nomor WhatsApp orang tua.
      String nomor = santri.noWaOrtu.replaceAll(RegExp(r'[^0-9]'), '');

      if (nomor.startsWith('0')) {
        nomor = '62${nomor.substring(1)}';
      } else if (nomor.startsWith('8')) {
        nomor = '62$nomor';
      }

      if (nomor.isEmpty) {
        pesan(context, 'Nomor WhatsApp orang tua belum tersedia.');
        return;
      }

      final nama = santri.nama;
      final kelas = santri.kelas;

      final pesanWa = '''
Assalamu'alaikum warahmatullahi wabarakatuh.

Yth. Bapak/Ibu Orang Tua/Wali dari $nama.

Kami dari Pondok Pesantren Al-Ma'arif ingin menyampaikan tugas pendampingan hafalan selama santri berada di rumah/liburan.

Nama Santri: $nama
Kelas: $kelas

TUGAS PENDAMPINGAN:
${tugas.instruksi}

${tugas.surahTarget.isNotEmpty ? 'Target Hafalan: ${tugas.surahTarget}\n' : ''}Batas Waktu: ${tugas.batasWaktu}

Mohon bantuan Bapak/Ibu untuk:
1. Mendampingi dan mengawasi kegiatan hafalan.
2. Mengingatkan santri agar rutin murojaah.
3. Memastikan tugas dilaksanakan sesuai target.

Terima kasih atas perhatian dan kerja sama Bapak/Ibu.

Wassalamu'alaikum warahmatullahi wabarakatuh.

SIMAHFAL - Pondok Pesantren Al-Ma'arif
''';

      final url = Uri.https(
        'wa.me',
        '/$nomor',
        {'text': pesanWa},
      );

      final berhasil = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!mounted) return;

      if (!berhasil) {
        pesan(context, 'WhatsApp tidak dapat dibuka.');
      }
    } catch (e) {
      if (!mounted) return;
      pesan(context, 'Gagal menyiapkan pesan WhatsApp.');
    } finally {
      if (mounted) {
        setState(() {
          _sedangMengirim.remove(id);
        });
      }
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
              onPressed: () => _bukaForm(),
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
      return const Center(child: CircularProgressIndicator());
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
      return RefreshIndicator(
        onRefresh: _muatData,
        child: ListView(
          children: const [
            SizedBox(height: 120),
            Kosong('Belum ada tugas rumah.'),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _muatData,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _tugas.length,
        itemBuilder: (context, index) {
          final tugas = _tugas[index];

          final namaSantri = tugas.namaSantri ?? 'Santri';
          final kelas = tugas.kelas ?? '';

          final statusAwal = statusTugas.contains(tugas.status)
              ? tugas.status
              : statusTugas.first;

          final id = tugas.id ?? tugas.santriId;
          final sedangMengirim = _sedangMengirim.contains(id);

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              namaSantri,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (kelas.isNotEmpty)
                              Text(
                                'Kelas $kelas',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (pilihan) {
                          if (pilihan == 'edit') {
                            _bukaForm(tugas: tugas);
                          } else if (pilihan == 'hapus') {
                            _hapusTugas(tugas);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined),
                                SizedBox(width: 8),
                                Text('Edit tugas'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'hapus',
                            child: Row(
                              children: [
                                Icon(Icons.delete_outline),
                                SizedBox(width: 8),
                                Text('Hapus tugas'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(),
                  Text(tugas.instruksi),
                  if (tugas.surahTarget.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text('Target: ${tugas.surahTarget}'),
                  ],
                  const SizedBox(height: 6),
                  Text('Batas waktu: ${tugas.batasWaktu}'),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: statusAwal,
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
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: sedangMengirim
                          ? null
                          : () => _kirimTugasKeOrtu(tugas),
                      icon: sedangMengirim
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                          : const Icon(Icons.chat),
                      label: Text(
                        sedangMengirim
                            ? 'Menyiapkan pesan...'
                            : 'Kirim Tugas ke Orang Tua',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF168B52),
                      ),
                    ),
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
