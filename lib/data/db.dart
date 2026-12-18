
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'models.dart';

class Db {
  Db._();

  static final Db instance = Db._();

  static const String kodePemulihanAwal = 'MAARIF-RESET-2026';

  Future<Database>? _db;

  Future<Database> get db => _db ??= _open();

  Future<Database> _open() async {
    final path = p.join(
      await getDatabasesPath(),
      'simahfal.db',
    );

    return openDatabase(
      path,
      version: 2,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE admin(
            username TEXT PRIMARY KEY,
            password_hash TEXT NOT NULL,
            recovery_code_hash TEXT
          )
        ''');

        await database.execute('''
          CREATE TABLE santri(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nis TEXT NOT NULL UNIQUE,
            nama TEXT NOT NULL,
            kelas TEXT NOT NULL,
            no_wa_ortu TEXT NOT NULL,
            alamat TEXT NOT NULL,
            foto_path TEXT
          )
        ''');

        await database.execute('''
          CREATE TABLE presensi(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            santri_id INTEGER NOT NULL REFERENCES santri(id) ON DELETE CASCADE,
            tanggal TEXT NOT NULL,
            status TEXT NOT NULL CHECK(status IN ('Hadir','Izin','Sakit','Alfa')),
            UNIQUE(santri_id, tanggal)
          )
        ''');

        await database.execute('''
          CREATE TABLE hafalan(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            santri_id INTEGER NOT NULL REFERENCES santri(id) ON DELETE CASCADE,
            tanggal_setor TEXT NOT NULL,
            surah TEXT NOT NULL,
            ayat_awal INTEGER NOT NULL,
            ayat_akhir INTEGER NOT NULL,
            jenis TEXT NOT NULL CHECK(jenis IN ('Baru','Murojaah')),
            catatan_ustaz TEXT
          )
        ''');

        await database.execute('''
          CREATE TABLE tugas_rumah(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            santri_id INTEGER NOT NULL REFERENCES santri(id) ON DELETE CASCADE,
            instruksi TEXT NOT NULL,
            surah_target TEXT,
            batas_waktu TEXT NOT NULL,
            status_tugas TEXT NOT NULL CHECK(status_tugas IN ('Belum','Sedang','Selesai'))
          )
        ''');

        await database.insert('admin', {
          'username': 'admin',
          'password_hash': _hash('admin123'),
          'recovery_code_hash': _hash(kodePemulihanAwal),
        });
      },
      onUpgrade: (database, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await database.execute(
            'ALTER TABLE admin ADD COLUMN recovery_code_hash TEXT',
          );

          await database.update(
            'admin',
            {
              'recovery_code_hash': _hash(kodePemulihanAwal),
            },
          );
        }
      },
    );
  }

  static String _hash(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  // LOGIN ADMIN
  Future<bool> login(String username, String password) async {
    final rows = await (await db).query(
      'admin',
      where: 'username = ? AND password_hash = ?',
      whereArgs: [username.trim(), _hash(password)],
    );

    return rows.isNotEmpty;
  }

  // RESET USERNAME DAN PASSWORD ADMIN
  Future<bool> resetAdminAccount({
    required String kodePemulihan,
    required String usernameBaru,
    required String passwordBaru,
  }) async {
    final database = await db;

    final admin = await database.query(
      'admin',
      where: 'recovery_code_hash = ?',
      whereArgs: [_hash(kodePemulihan.trim())],
    );

    if (admin.isEmpty) {
      return false;
    }

    await database.update(
      'admin',
      {
        'username': usernameBaru.trim(),
        'password_hash': _hash(passwordBaru),
      },
      where: 'recovery_code_hash = ?',
      whereArgs: [_hash(kodePemulihan.trim())],
    );

    return true;
  }

  // DATA SANTRI
  Future<List<Santri>> daftarSantri({
    String cari = '',
    String? kelas,
  }) async {
    final database = await db;

    final where = <String>[];
    final args = <Object?>[];

    if (cari.trim().isNotEmpty) {
      where.add('(nama LIKE ? OR nis LIKE ?)');
      args.addAll(['%${cari.trim()}%', '%${cari.trim()}%']);
    }

    if (kelas != null && kelas.isNotEmpty) {
      where.add('kelas = ?');
      args.add(kelas);
    }

    final rows = await database.query(
      'santri',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'nama ASC',
    );

    return rows.map((row) => Santri.fromMap(row)).toList();
  }

  Future<List<String>> daftarKelas() async {
    final rows = await (await db).rawQuery(
      'SELECT DISTINCT kelas FROM santri ORDER BY kelas ASC',
    );

    return rows.map((row) => row['kelas'] as String).toList();
  }

  Future<int> tambahSantri(Santri santri) async {
    final map = santri.toMap();
    map.remove('id');

    return (await db).insert('santri', map);
  }

  Future<int> ubahSantri(Santri santri) async {
    if (santri.id == null) {
      throw ArgumentError('ID santri tidak boleh kosong');
    }

    return (await db).update(
      'santri',
      santri.toMap(),
      where: 'id = ?',
      whereArgs: [santri.id],
    );
  }

  Future<int> hapusSantri(int id) async {
    return (await db).delete(
      'santri',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // PRESENSI
  Future<void> simpanPresensi(
      int santriId,
      String tanggal,
      String status,
      ) async {
    await (await db).insert(
      'presensi',
      {
        'santri_id': santriId,
        'tanggal': tanggal,
        'status': status,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, Object?>>> daftarPresensi(
      String tanggal,
      ) async {
    return (await db).rawQuery(
      '''
      SELECT presensi.*, santri.nama, santri.nis, santri.kelas
      FROM presensi
      INNER JOIN santri ON santri.id = presensi.santri_id
      WHERE presensi.tanggal = ?
      ORDER BY santri.nama ASC
      ''',
      [tanggal],
    );
  }

  // RIWAYAT PRESENSI PER SANTRI
  Future<List<Map<String, Object?>>> riwayatPresensi(
      int santriId, {
        required String dariTanggal,
        required String sampaiTanggal,
      }) async {
    return (await db).query(
      'presensi',
      where: '''
        santri_id = ?
        AND tanggal >= ?
        AND tanggal <= ?
      ''',
      whereArgs: [
        santriId,
        dariTanggal,
        sampaiTanggal,
      ],
      orderBy: 'tanggal DESC',
    );
  }

  // RIWAYAT HAFALAN
  Future<List<Hafalan>> riwayatHafalan(int santriId) async {
    final rows = await (await db).rawQuery(
      '''
      SELECT *,
        catatan_ustaz AS catatan
      FROM hafalan
      WHERE santri_id = ?
      ORDER BY tanggal_setor DESC, id DESC
      ''',
      [santriId],
    );

    return rows.map((row) => Hafalan.fromMap(row)).toList();
  }

  // TAMBAH HAFALAN
  Future<int> tambahHafalan(Hafalan hafalan) async {
    return (await db).insert(
      'hafalan',
      {
        'santri_id': hafalan.santriId,
        'tanggal_setor': hafalan.tanggalSetor,
        'surah': hafalan.surah,
        'ayat_awal': hafalan.ayatAwal,
        'ayat_akhir': hafalan.ayatAkhir,
        'jenis': hafalan.jenis,
        'catatan_ustaz': hafalan.catatan,
      },
    );
  }

  // EDIT HAFALAN
  Future<int> ubahHafalan(Hafalan hafalan) async {
    if (hafalan.id == null) {
      throw ArgumentError('ID hafalan tidak boleh kosong');
    }

    return (await db).update(
      'hafalan',
      {
        'santri_id': hafalan.santriId,
        'tanggal_setor': hafalan.tanggalSetor,
        'surah': hafalan.surah,
        'ayat_awal': hafalan.ayatAwal,
        'ayat_akhir': hafalan.ayatAkhir,
        'jenis': hafalan.jenis,
        'catatan_ustaz': hafalan.catatan,
      },
      where: 'id = ?',
      whereArgs: [hafalan.id],
    );
  }

  // HAPUS HAFALAN
  Future<int> hapusHafalan(int id) async {
    return (await db).delete(
      'hafalan',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // TUGAS RUMAH
  Future<List<TugasRumah>> daftarTugasRumah() async {
    final rows = await (await db).rawQuery('''
      SELECT
        tugas_rumah.*,
        tugas_rumah.status_tugas AS status,
        santri.nama,
        santri.kelas
      FROM tugas_rumah
      INNER JOIN santri ON santri.id = tugas_rumah.santri_id
      ORDER BY tugas_rumah.id DESC
    ''');

    return rows.map((row) => TugasRumah.fromMap(row)).toList();
  }

  Future<int> tambahTugasRumah(TugasRumah tugas) async {
    return (await db).insert(
      'tugas_rumah',
      {
        'santri_id': tugas.santriId,
        'instruksi': tugas.instruksi,
        'surah_target': tugas.surahTarget,
        'batas_waktu': tugas.batasWaktu,
        'status_tugas': tugas.status,
      },
    );
  }

  Future<int> ubahStatusTugas(int id, String status) async {
    return (await db).update(
      'tugas_rumah',
      {'status_tugas': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> hapusTugasRumah(int id) async {
    return (await db).delete(
      'tugas_rumah',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // MENGUBAH DATA TUGAS RUMAH
  Future<int> ubahTugasRumah(TugasRumah tugas) async {
    if (tugas.id == null) {
      throw ArgumentError('ID tugas tidak boleh kosong');
    }

    return (await db).update(
      'tugas_rumah',
      {
        'santri_id': tugas.santriId,
        'instruksi': tugas.instruksi,
        'surah_target': tugas.surahTarget,
        'batas_waktu': tugas.batasWaktu,
        'status_tugas': tugas.status,
      },
      where: 'id = ?',
      whereArgs: [tugas.id],
    );
  }
}
