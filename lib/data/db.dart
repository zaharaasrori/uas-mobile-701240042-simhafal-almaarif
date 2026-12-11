
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Database utama SIMHAFAL.
class Db {
  Db._();

  static final Db instance = Db._();

  Future<Database>? _db;

  Future<Database> get db => _db ??= _open();

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'simahfal.db');

    return openDatabase(
      path,
      version: 1,
      onConfigure: (d) => d.execute('PRAGMA foreign_keys = ON'),
      onCreate: (d, _) async {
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

  static String _hash(String s) =>
      sha256.convert(utf8.encode(s)).toString();

  Future<bool> login(String username, String password) async {
    final rows = await (await db).query(
      'admin',
      where: 'username = ? AND password_hash = ?',
      whereArgs: [username, _hash(password)],
    );

    return rows.isNotEmpty;
  }
}
