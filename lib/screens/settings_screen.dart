
import 'package:flutter/material.dart';

import '../services/notification_service.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  TimeOfDay _jamPengingat = const TimeOfDay(hour: 19, minute: 0);
  bool _pengingatAktif = false;
  bool _memproses = false;

  Future<void> _pilihJam() async {
    final hasil = await showTimePicker(
      context: context,
      initialTime: _jamPengingat,
    );

    if (hasil != null) {
      setState(() {
        _jamPengingat = hasil;
      });
    }
  }

  Future<void> _tesNotifikasi() async {
    setState(() => _memproses = true);

    try {
      await NotificationService.instance.mintaIzin();
      await NotificationService.instance.tesNotifikasi();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notifikasi tes berhasil dikirim.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tes notifikasi gagal: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _memproses = false);
      }
    }
  }

  Future<void> _aktifkanPengingat() async {
    setState(() => _memproses = true);

    try {
      await NotificationService.instance.mintaIzin();

      await NotificationService.instance.jadwalkanPengingat(
        jam: _jamPengingat.hour,
        menit: _jamPengingat.minute,
      );

      if (!mounted) return;

      setState(() {
        _pengingatAktif = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengingat rekap berhasil dijadwalkan.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengatur pengingat: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _memproses = false);
      }
    }
  }

  Future<void> _batalkanPengingat() async {
    setState(() => _memproses = true);

    try {
      await NotificationService.instance.batalkanPengingat();

      if (!mounted) return;

      setState(() {
        _pengingatAktif = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengingat berhasil dibatalkan.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membatalkan pengingat: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _memproses = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.notifications_active),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Pengingat Rekap Orang Tua',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Atur waktu agar admin ingat mengirim laporan '
                    'hafalan dan presensi santri kepada orang tua.',
                  ),
                  const SizedBox(height: 18),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.access_time),
                    title: const Text('Jam pengingat'),
                    subtitle: Text(_jamPengingat.format(context)),
                    trailing: const Icon(Icons.edit),
                    onTap: _memproses ? null : _pilihJam,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed:
                          _memproses ? null : _aktifkanPengingat,
                      icon: const Icon(Icons.notifications_active),
                      label: const Text('Aktifkan Pengingat'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _memproses || !_pengingatAktif
                          ? null
                          : _batalkanPengingat,
                      icon: const Icon(Icons.notifications_off),
                      label: const Text('Batalkan Pengingat'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _memproses ? null : _tesNotifikasi,
                      icon: const Icon(Icons.notification_add),
                      label: const Text('Tes Notifikasi'),
                    ),
                  ),
                  if (_pengingatAktif) ...[
                    const SizedBox(height: 10),
                    const Text(
                      'Pengingat aktif untuk jadwal berikutnya.',
                      style: TextStyle(color: Colors.green),
                    ),
                  ],
                  if (_memproses)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            onPressed: () => Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => const LoginScreen(),
              ),
              (_) => false,
            ),
          ),
        ],
      ),
    );
  }
}
