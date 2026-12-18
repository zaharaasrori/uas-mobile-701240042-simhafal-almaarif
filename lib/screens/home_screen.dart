
import 'package:flutter/material.dart';

import '../data/db.dart';
import '../data/models.dart';
import 'santri_tab.dart';
import 'presensi_tab.dart';
import 'tugas_tab.dart';
import 'settings_screen.dart';

const Color warnaHijau = Color(0xFF075B35);
const Color warnaEmas = Color(0xFFD6B638);
const Color warnaLatar = Color(0xFFF8F8F0);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final List<String> _judul = [
    'Dashboard',
    'Data Santri',
    'Presensi',
    'Tugas Rumah',
    'Pengaturan',
  ];

  @override
  Widget build(BuildContext context) {
    final halaman = [
      _DashboardTab(
        onNavigate: (index) {
          setState(() {
            _index = index;
          });
        },
      ),
      const SantriTab(),
      const PresensiTab(),
      const TugasTab(),
      const SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: warnaLatar,
      appBar: AppBar(
        backgroundColor: warnaHijau,
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: Row(
          children: [
            ClipOval(
              child: Image.asset(
                'assets/logo_maarif.jpg',
                width: 38,
                height: 38,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.menu_book_rounded,
                    color: warnaEmas,
                    size: 34,
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _judul[_index],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 19,
                ),
              ),
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _index,
        children: halaman,
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: warnaEmas.withValues(alpha: 0.25),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                color: warnaHijau,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              );
            }
            return const TextStyle(
              color: Colors.black54,
              fontSize: 11,
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: warnaHijau);
            }
            return const IconThemeData(color: Colors.black54);
          }),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (index) {
            setState(() {
              _index = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people),
              label: 'Santri',
            ),
            NavigationDestination(
              icon: Icon(Icons.fact_check_outlined),
              selectedIcon: Icon(Icons.fact_check),
              label: 'Presensi',
            ),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment),
              label: 'Tugas',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Pengaturan',
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardTab extends StatefulWidget {
  final ValueChanged<int> onNavigate;

  const _DashboardTab({
    required this.onNavigate,
  });

  @override
  State<_DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<_DashboardTab> {
  int _jumlahSantri = 0;
  int _jumlahTugas = 0;
  int _tugasBelumSelesai = 0;

  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muatRingkasan();
  }

  Future<void> _muatRingkasan() async {
    setState(() {
      _memuat = true;
      _error = null;
    });

    try {
      final List<Santri> santri =
      await Db.instance.daftarSantri();

      final List<TugasRumah> tugas =
      await Db.instance.daftarTugasRumah();

      if (!mounted) return;

      setState(() {
        _jumlahSantri = santri.length;
        _jumlahTugas = tugas.length;
        _tugasBelumSelesai =
            tugas.where((item) => item.status != 'Selesai').length;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Gagal memuat ringkasan dashboard.';
        _memuat = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: warnaHijau,
      onRefresh: _muatRingkasan,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  warnaHijau,
                  Color(0xFF0B7547),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: warnaEmas,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: warnaHijau.withValues(alpha: 0.18),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/logo_maarif.jpg',
                          width: 65,
                          height: 65,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox(
                              width: 65,
                              height: 65,
                              child: Icon(
                                Icons.menu_book_rounded,
                                color: warnaHijau,
                                size: 38,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SIMAHFAL',
                            style: TextStyle(
                              color: warnaEmas,
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                          Text(
                            "AL MA'ARIF",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Jambi',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Container(
                  height: 1,
                  color: warnaEmas.withValues(alpha: 0.8),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Assalamu’alaikum!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Selamat datang di aplikasi SIMAHFAL Al-Ma’arif.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Sistem Informasi Manajemen Hafalan Al-Qur’an',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Ringkasan Data',
            style: TextStyle(
              color: warnaHijau,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 14),

          if (_memuat)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: CircularProgressIndicator(
                  color: warnaHijau,
                ),
              ),
            )
          else if (_error != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(_error!),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _muatRingkasan,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          else
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _KartuRingkasan(
                        judul: 'Jumlah Santri',
                        jumlah: _jumlahSantri,
                        ikon: Icons.people_alt_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _KartuRingkasan(
                        judul: 'Jumlah Tugas',
                        jumlah: _jumlahTugas,
                        ikon: Icons.assignment_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _KartuRingkasan(
                  judul: 'Tugas Belum Selesai',
                  jumlah: _tugasBelumSelesai,
                  ikon: Icons.pending_actions_outlined,
                ),
              ],
            ),

          const SizedBox(height: 26),

          const Text(
            'Menu Utama',
            style: TextStyle(
              color: warnaHijau,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          _MenuDashboard(
            ikon: Icons.people_alt_outlined,
            judul: 'Data Santri',
            deskripsi: 'Kelola informasi dan data santri.',
            onTap: () => widget.onNavigate(1),
          ),

          _MenuDashboard(
            ikon: Icons.fact_check_outlined,
            judul: 'Presensi Santri',
            deskripsi: 'Catat dan pantau kehadiran santri.',
            onTap: () => widget.onNavigate(2),
          ),

          _MenuDashboard(
            ikon: Icons.menu_book_outlined,
            judul: 'Tugas Rumah',
            deskripsi: 'Kelola dan pantau tugas hafalan santri.',
            onTap: () => widget.onNavigate(3),
          ),

          const SizedBox(height: 22),

          const Center(
            child: Text(
              'PONDOK PESANTREN AL-MA’ARIF',
              style: TextStyle(
                color: warnaHijau,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),

          const SizedBox(height: 5),

          const Center(
            child: Text(
              'SIMAHFAL • Sistem Informasi Hafalan Santri',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black45,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuRingkasan extends StatelessWidget {
  final String judul;
  final int jumlah;
  final IconData ikon;

  const _KartuRingkasan({
    required this.judul,
    required this.jumlah,
    required this.ikon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: warnaEmas.withValues(alpha: 0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: warnaHijau.withValues(alpha: 0.10),
              child: Icon(
                ikon,
                color: warnaHijau,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    jumlah.toString(),
                    style: const TextStyle(
                      color: warnaHijau,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuDashboard extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String deskripsi;
  final VoidCallback onTap;

  const _MenuDashboard({
    required this.ikon,
    required this.judul,
    required this.deskripsi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 11),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(
          color: warnaEmas.withValues(alpha: 0.45),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 5,
        ),
        leading: CircleAvatar(
          backgroundColor: warnaHijau,
          child: Icon(
            ikon,
            color: Colors.white,
          ),
        ),
        title: Text(
          judul,
          style: const TextStyle(
            color: warnaHijau,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(deskripsi),
        trailing: const Icon(
          Icons.chevron_right,
          color: warnaEmas,
        ),
      ),
    );
  }
}
