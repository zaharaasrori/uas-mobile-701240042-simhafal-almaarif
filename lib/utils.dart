
const _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

/// Format tanggal untuk database: yyyy-MM-dd.
String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';

String tanggalIndo(DateTime d) =>
    '${d.day} ${_bulan[d.month - 1]} ${d.year}';

String tanggalIndoIso(String iso) =>
    tanggalIndo(DateTime.parse(iso));

/// Mengubah nomor 08xx atau +62xx menjadi 62xx.
String normalisasiWa(String input) {
  var n = input.replaceAll(RegExp(r'[^0-9]'), '');

  if (n.startsWith('0')) {
    n = '62${n.substring(1)}';
  } else if (n.startsWith('8')) {
    n = '62$n';
  }

  return n;
}

String? wajib(String? v, String label) =>
    (v == null || v.trim().isEmpty)
        ? '$label wajib diisi'
        : null;

String? validasiWa(String? v) {
  if (v == null || v.trim().isEmpty) {
    return 'No WA Orang Tua wajib diisi';
  }

  if (!RegExp(r'^[0-9+\-\s]+$').hasMatch(v)) {
    return 'Hanya boleh angka';
  }

  final n = normalisasiWa(v);

  if (!n.startsWith('628') || n.length < 11 || n.length > 15) {
    return 'Nomor tidak valid (contoh: 081234567890)';
  }

  return null;
}
