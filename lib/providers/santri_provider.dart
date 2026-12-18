
import 'package:flutter/foundation.dart';

import '../data/db.dart';
import '../data/models.dart';

class SantriProvider extends ChangeNotifier {
  List<Santri> _daftarSantri = [];

  bool _memuat = false;
  String? _error;

  List<Santri> get daftarSantri => _daftarSantri;

  bool get memuat => _memuat;

  String? get error => _error;

  Future<void> muatSantri({
    String cari = '',
    String? kelas,
  }) async {
    _memuat = true;
    _error = null;
    notifyListeners();

    try {
      _daftarSantri = await Db.instance.daftarSantri(
        cari: cari,
        kelas: kelas,
      );
    } catch (e) {
      _error = e.toString();
    }

    _memuat = false;
    notifyListeners();
  }

  Future<void> tambahSantri(Santri santri) async {
    try {
      await Db.instance.tambahSantri(santri);
      await muatSantri();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> ubahSantri(Santri santri) async {
    try {
      await Db.instance.ubahSantri(santri);
      await muatSantri();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> hapusSantri(int id) async {
    try {
      await Db.instance.hapusSantri(id);
      await muatSantri();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
