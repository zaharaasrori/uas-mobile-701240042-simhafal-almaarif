
const statusPresensi = ['Hadir', 'Izin', 'Sakit', 'Alfa'];
const jenisHafalan = ['Baru', 'Murojaah'];
const statusTugas = ['Belum', 'Sedang', 'Selesai'];

class Santri {
  final int? id;
  final String nis;
  final String nama;
  final String kelas;
  final String noWaOrtu;
  final String alamat;
  final String? fotoPath;

  const Santri({
    this.id,
    required this.nis,
    required this.nama,
    required this.kelas,
    required this.noWaOrtu,
    required this.alamat,
    this.fotoPath,
  });

  Map<String, Object?> toMap() => {
    'id': id,
    'nis': nis,
    'nama': nama,
    'kelas': kelas,
    'no_wa_ortu': noWaOrtu,
    'alamat': alamat,
    'foto_path': fotoPath,
  };

  factory Santri.fromMap(Map<String, Object?> m) => Santri(
    id: m['id'] as int,
    nis: m['nis'] as String,
    nama: m['nama'] as String,
    kelas: m['kelas'] as String,
    noWaOrtu: m['no_wa_ortu'] as String,
    alamat: m['alamat'] as String,
    fotoPath: m['foto_path'] as String?,
  );
}

class Hafalan {
  final int? id;
  final int santriId;
  final String tanggalSetor;
  final String surah;
  final int ayatAwal;
  final int ayatAkhir;
  final String jenis;
  final String catatan;

  const Hafalan({
    this.id,
    required this.santriId,
    required this.tanggalSetor,
    required this.surah,
    required this.ayatAwal,
    required this.ayatAkhir,
    required this.jenis,
    this.catatan = '',
  });

  int get jumlahAyat => ayatAkhir - ayatAwal + 1;

  Map<String, Object?> toMap() => {
    'id': id,
    'santri_id': santriId,
    'tanggal_setor': tanggalSetor,
    'surah': surah,
    'ayat_awal': ayatAwal,
    'ayat_akhir': ayatAkhir,
    'jenis': jenis,
    'catatan_ustaz': catatan,
  };

  factory Hafalan.fromMap(Map<String, Object?> m) => Hafalan(
    id: m['id'] as int,
    santriId: m['santri_id'] as int,
    tanggalSetor: m['tanggal_setor'] as String,
    surah: m['surah'] as String,
    ayatAwal: m['ayat_awal'] as int,
    ayatAkhir: m['ayat_akhir'] as int,
    jenis: m['jenis'] as String,
    catatan: (m['catatan_ustaz'] as String?) ?? '',
  );
}

class TugasRumah {
  final int? id;
  final int santriId;
  final String instruksi;
  final String surahTarget;
  final String batasWaktu;
  final String status;

  /// Hanya terisi dari query gabungan dengan tabel santri.
  final String namaSantri;
  final String kelas;

  const TugasRumah({
    this.id,
    required this.santriId,
    required this.instruksi,
    this.surahTarget = '',
    required this.batasWaktu,
    this.status = 'Belum',
    this.namaSantri = '',
    this.kelas = '',
  });

  Map<String, Object?> toMap() => {
    'id': id,
    'santri_id': santriId,
    'instruksi': instruksi,
    'surah_target': surahTarget,
    'batas_waktu': batasWaktu,
    'status_tugas': status,
  };

  factory TugasRumah.fromMap(Map<String, Object?> m) => TugasRumah(
    id: m['id'] as int,
    santriId: m['santri_id'] as int,
    instruksi: m['instruksi'] as String,
    surahTarget: (m['surah_target'] as String?) ?? '',
    batasWaktu: m['batas_waktu'] as String,
    status: m['status_tugas'] as String,
    namaSantri: (m['nama'] as String?) ?? '',
    kelas: (m['kelas'] as String?) ?? '',
  );
}
