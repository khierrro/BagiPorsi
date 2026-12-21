import 'package:flutter/material.dart';

/// Tingkat keamanan/kesegaran makanan berdasarkan sisa waktu batas aman.
enum FreshnessLevel {
  segar(
    'Segar',
    'Kualitas terbaik, ideal dikonsumsi segera.',
    Icons.eco_rounded,
    Color(0xFF116734),
    Color(0xFFE3F5E8),
  ),
  baik(
    'Baik',
    'Periksa kondisi dan riwayat penyimpanan sebelum mengambil.',
    Icons.thumb_up_alt_rounded,
    Color(0xFF755000),
    Color(0xFFFFF3D6),
  ),
  cukup(
    'Cukup',
    'Mendekati batas waktu yang dicantumkan toko.',
    Icons.schedule_rounded,
    Color(0xFF944000),
    Color(0xFFFFE9D6),
  ),
  tidakLayak(
    'Tidak layak',
    'Sudah melewati batas aman. Jangan dikonsumsi.',
    Icons.block_rounded,
    Color(0xFFB3261E),
    Color(0xFFFDECEA),
  );

  const FreshnessLevel(
    this.label,
    this.description,
    this.icon,
    this.color,
    this.background,
  );

  final String label, description;
  final IconData icon;
  final Color color, background;
}

/// Data keamanan pangan per makanan: berapa lama sejak dimasak dan berapa lama
/// makanan aman dikonsumsi. Nilai ini diisi penjual saat mengunggah porsi.
class FoodFreshness {
  const FoodFreshness({
    required this.process,
    required this.minutesSinceCooked,
    required this.safeMinutes,
    required this.storage,
    required this.checks,
  });

  /// Kata kerja proses, mis. "Dimasak", "Dipanggang", "Dikemas".
  final String process;
  final int minutesSinceCooked, safeMinutes;
  final String storage;

  /// Hal yang perlu dicek pembeli untuk makanan ini.
  final List<String> checks;

  int get minutesLeft =>
      safeMinutes > minutesSinceCooked ? safeMinutes - minutesSinceCooked : 0;

  /// Acuan waktu tetap selama aplikasi berjalan: tanggal dan jam saat
  /// aplikasi diakses. Semua waktu masak dan batas konsumsi dihitung dari sini,
  /// sehingga selalu dinamis mengikuti kapan aplikasi dibuka.
  static final DateTime _sessionStart = DateTime.now();

  /// Waktu makanan dimasak. [ref] hanya untuk pengujian.
  DateTime cookedAt([DateTime? ref]) =>
      (ref ?? _sessionStart).subtract(Duration(minutes: minutesSinceCooked));

  /// Batas aman konsumsi.
  DateTime safeUntil([DateTime? ref]) =>
      cookedAt(ref).add(Duration(minutes: safeMinutes));

  int _elapsed(DateTime at, DateTime? cooked) =>
      at.difference(cooked ?? cookedAt()).inMinutes;

  /// Persentase kelayakan makanan pada waktu [at]: 100% saat baru dimasak,
  /// menurun hingga 0% pada batas aman. [cooked] memakai waktu masak yang
  /// tersimpan (mis. dari klaim) bila ada.
  int percentAt(DateTime at, {DateTime? cooked}) {
    final e = _elapsed(at, cooked);
    if (e <= 0) return 100;
    if (e >= safeMinutes) return 0;
    return ((1 - e / safeMinutes) * 100).round();
  }

  /// Level kelayakan pada waktu [at].
  FreshnessLevel levelAtTime(DateTime at, {DateTime? cooked}) {
    final e = _elapsed(at, cooked);
    if (e >= safeMinutes) return FreshnessLevel.tidakLayak;
    final f = e <= 0 ? 0.0 : e / safeMinutes;
    if (f < 0.34) return FreshnessLevel.segar;
    if (f < 0.67) return FreshnessLevel.baik;
    return FreshnessLevel.cukup;
  }

  /// Level saat ini.
  FreshnessLevel get level => levelAtTime(DateTime.now());

  static String _fmt(int minutes) {
    final d = minutes ~/ 1440;
    final h = (minutes % 1440) ~/ 60;
    final m = minutes % 60;
    final parts = <String>[
      if (d > 0) '$d hari',
      if (h > 0) '$h jam',
      if (m > 0 && d == 0) '$m menit',
    ];
    return parts.isEmpty ? '0 menit' : parts.join(' ');
  }

  /// Sisa waktu aman pada waktu [at], atau "Lewat ..." bila sudah terlampaui.
  String leftLabelAt(DateTime at, {DateTime? cooked}) {
    final left = safeMinutes - _elapsed(at, cooked);
    return left > 0 ? _fmt(left) : 'Lewat ${_fmt(-left)}';
  }

  /// Format tanggal dan jam, contoh: "04/12/2026, 11.17".
  static String clock(DateTime t) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(t.day)}/${two(t.month)}/${t.year}, ${two(t.hour)}.${two(t.minute)}';
  }

  static const _byFood = <String, FoodFreshness>{
    'Roti Gandum & Croissant': FoodFreshness(
      process: 'Dipanggang',
      minutesSinceCooked: 180,
      safeMinutes: 1440,
      storage: 'Simpan di suhu ruang dalam wadah tertutup.',
      checks: ['Tidak ada bercak jamur', 'Aroma mentega/gandum normal'],
    ),
    'Nasi Uduk Komplit': FoodFreshness(
      process: 'Dimasak',
      minutesSinceCooked: 150,
      safeMinutes: 360,
      storage:
          'Tanyakan waktu dan cara penyimpanan nasi serta lauk kepada toko.',
      checks: ['Nasi tidak berlendir', 'Tidak berbau asam', 'Lauk tidak basi'],
    ),
    'Paket Sayuran Segar': FoodFreshness(
      process: 'Dikemas',
      minutesSinceCooked: 600,
      safeMinutes: 4920, // sisa waktu aman 3 hari dari sekarang
      storage:
          'Simpan di kulkas (lemari pendingin) bila tidak langsung dimasak.',
      checks: ['Daun tidak layu/menguning', 'Tidak ada bagian berlendir'],
    ),
    'Paket Buah Campur': FoodFreshness(
      process: 'Dipotong',
      minutesSinceCooked: 330,
      safeMinutes: 480,
      storage: 'Buah potong sebaiknya disimpan dingin dan dimakan secepatnya.',
      checks: ['Tidak berair berlebihan', 'Aroma segar, tidak fermentasi'],
    ),
  };

  static const _fallback = FoodFreshness(
    process: 'Dimasak',
    minutesSinceCooked: 120,
    safeMinutes: 480,
    storage: 'Simpan tertutup dan konsumsi secepatnya.',
    checks: ['Warna normal', 'Aroma normal', 'Tekstur tidak berlendir'],
  );

  /// Mencari data berdasarkan nama makanan; memakai nilai bawaan bila tidak ada.
  static FoodFreshness of(String foodName) => _byFood[foodName] ?? _fallback;
}
