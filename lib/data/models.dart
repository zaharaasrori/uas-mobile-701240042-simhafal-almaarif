
class Santri {
  final int? id;
  final String nis;
  final String nama;
  final String kelas;
  final String noWaOrtu;
  final String alamat;
  final String? fotoPath;

  Santri({
    this.id,
    required this.nis,
    required this.nama,
    required this.kelas,
    required this.noWaOrtu,
    required this.alamat,
    this.fotoPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nis': nis,
      'nama': nama,
      'kelas': kelas,
      'no_wa_ortu': noWaOrtu,
      'alamat': alamat,
      'foto_path': fotoPath,
    };
  }

  factory Santri.fromMap(Map<String, dynamic> map) {
    return Santri(
      id: map['id'] as int?,
      nis: map['nis'] as String,
      nama: map['nama'] as String,
      kelas: map['kelas'] as String,
      noWaOrtu: map['no_wa_ortu'] as String,
      alamat: map['alamat'] as String,
      fotoPath: map['foto_path'] as String?,
    );
  }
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

  Hafalan({
    this.id,
    required this.santriId,
    required this.tanggalSetor,
    required this.surah,
    required this.ayatAwal,
    required this.ayatAkhir,
    required this.jenis,
    required this.catatan,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'santri_id': santriId,
      'tanggal_setor': tanggalSetor,
      'surah': surah,
      'ayat_awal': ayatAwal,
      'ayat_akhir': ayatAkhir,
      'jenis': jenis,
      'catatan': catatan,
    };
  }

  factory Hafalan.fromMap(Map<String, dynamic> map) {
    return Hafalan(
      id: map['id'] as int?,
      santriId: map['santri_id'] as int,
      tanggalSetor: map['tanggal_setor'] as String,
      surah: map['surah'] as String,
      ayatAwal: map['ayat_awal'] as int,
      ayatAkhir: map['ayat_akhir'] as int,
      jenis: map['jenis'] as String,
      catatan: (map['catatan'] as String?) ?? '',
    );
  }
}

class TugasRumah {
  final int? id;
  final int santriId;
  final String instruksi;
  final String surahTarget;
  final String batasWaktu;
  final String status;
  final String? namaSantri;
  final String? kelas;

  TugasRumah({
    this.id,
    required this.santriId,
    required this.instruksi,
    required this.surahTarget,
    required this.batasWaktu,
    required this.status,
    this.namaSantri,
    this.kelas,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'santri_id': santriId,
      'instruksi': instruksi,
      'surah_target': surahTarget,
      'batas_waktu': batasWaktu,
      'status': status,
    };
  }

  factory TugasRumah.fromMap(Map<String, dynamic> map) {
    return TugasRumah(
      id: map['id'] as int?,
      santriId: map['santri_id'] as int,
      instruksi: map['instruksi'] as String,
      surahTarget: (map['surah_target'] as String?) ?? '',
      batasWaktu: map['batas_waktu'] as String,
      status: map['status'] as String,
      namaSantri: map['nama_santri'] as String?,
      kelas: map['kelas'] as String?,
    );
  }
}

const statusPresensi = [
  'Hadir',
  'Izin',
  'Sakit',
  'Alfa',
];

const jenisHafalan = [
  'Baru',
  'Murojaah',
];

const statusTugas = [
  'Belum',
  'Sedang',
  'Selesai',
];
