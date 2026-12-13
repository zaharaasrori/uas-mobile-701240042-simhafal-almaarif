
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'models.dart';

class Db {
  Db._();

  static final Db instance = Db._();

  Future<Database>? _db;

  Future<Database> get db => _db ??= _open();

  Future<Database> _open() async {
    final path = p.join(
      await getDatabasesPath(),
      'simahfal.db',
    );

    return openDatabase(
      path,
      version: 1,
      onConfigure: (d) async {
        await d.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (d, version) async {
        await d.execute('''
          CREATE TABLE admin(
            username TEXT PRIMARY KEY,
            password_hash TEXT NOT NULL
          )
        ''');

        await d.execute('''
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

        await d.execute('''
          CREATE TABLE presensi(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            santri_id INTEGER NOT NULL REFERENCES santri(id) ON DELETE CASCADE,
            tanggal TEXT NOT NULL,
            status TEXT NOT NULL CHECK(status IN ('Hadir','Izin','Sakit','Alfa')),
            UNIQUE(santri_id, tanggal)
          )
        ''');

        await d.execute('''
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

        await d.execute('''
          CREATE TABLE tugas_rumah(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            santri_id INTEGER NOT NULL REFERENCES santri(id) ON DELETE CASCADE,
            instruksi TEXT NOT NULL,
            surah_target TEXT,
            batas_waktu TEXT NOT NULL,
            status_tugas TEXT NOT NULL CHECK(status_tugas IN ('Belum','Sedang','Selesai'))
          )
        ''');

        await d.insert('admin', {
          'username': 'admin',
          'password_hash': _hash('admin123'),
        });
      },
    );
  }

  static String _hash(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  Future<bool> login(String username, String password) async {
    final rows = await (await db).query(
      'admin',
      where: 'username = ? AND password_hash = ?',
      whereArgs: [username, _hash(password)],
    );

    return rows.isNotEmpty;
  }

  // Menampilkan semua data santri.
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

  // Menampilkan daftar kelas.
  Future<List<String>> daftarKelas() async {
    final rows = await (await db).rawQuery(
      'SELECT DISTINCT kelas FROM santri ORDER BY kelas ASC',
    );

    return rows
        .map((row) => row['kelas'] as String)
        .toList();
  }

  // Menambahkan santri baru.
  Future<int> tambahSantri(Santri santri) async {
    final map = santri.toMap();
    map.remove('id');

    return (await db).insert(
      'santri',
      map,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // Mengubah data santri.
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

  // Menghapus data santri.
  Future<int> hapusSantri(int id) async {
    return (await db).delete(
      'santri',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Menyimpan presensi santri.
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

  // Menampilkan presensi berdasarkan tanggal.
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

  // Menampilkan semua tugas rumah.
  Future<List<TugasRumah>> daftarTugasRumah() async {
    final rows = await (await db).rawQuery('''
      SELECT tugas_rumah.*, santri.nama, santri.kelas
      FROM tugas_rumah
      INNER JOIN santri
        ON santri.id = tugas_rumah.santri_id
      ORDER BY tugas_rumah.id DESC
    ''');

    return rows
        .map((row) => TugasRumah.fromMap(row))
        .toList();
  }

  // Menambahkan tugas rumah.
  Future<int> tambahTugasRumah(TugasRumah tugas) async {
    final map = tugas.toMap();
    map.remove('id');

    return (await db).insert(
      'tugas_rumah',
      map,
    );
  }

  // Mengubah status tugas.
  Future<int> ubahStatusTugas(
      int id,
      String status,
      ) async {
    return (await db).update(
      'tugas_rumah',
      {'status_tugas': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Menghapus tugas rumah.
  Future<int> hapusTugasRumah(int id) async {
    return (await db).delete(
      'tugas_rumah',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

}
