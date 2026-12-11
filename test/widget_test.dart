
import 'package:flutter_test/flutter_test.dart';
import 'package:simahfal/utils.dart';

void main() {
  test('format tanggal', () {
    expect(isoDate(DateTime(2026, 12, 3)), '2026-12-03');
    expect(tanggalIndo(DateTime(2026, 12, 3)), '3 Desember 2026');
  });

  test('normalisasi dan validasi nomor WA', () {
    expect(normalisasiWa('0812-3456-7890'), '6281234567890');
    expect(validasiWa('081234567890'), isNull);
    expect(validasiWa('12345'), isNotNull);
  });

  test('field wajib', () {
    expect(wajib('  ', 'Username'), 'Username wajib diisi');
    expect(wajib('admin', 'Username'), isNull);
  });
}
