/// Jam operasional toko untuk menentukan jadwal pengambilan yang valid.
class StoreHours {
  const StoreHours(
    this.openHour,
    this.openMinute,
    this.closeHour,
    this.closeMinute,
  );

  /// Bila false, semua jam dianggap buka. Dipakai pengujian agar tes tidak
  /// bergantung pada jam saat tes dijalankan.
  static bool enforced = true;

  final int openHour, openMinute, closeHour, closeMinute;

  int get _open => openHour * 60 + openMinute;
  int get _close => closeHour * 60 + closeMinute;

  /// Toko dianggap buka sejak jam buka hingga sebelum jam tutup.
  bool isOpenAt(DateTime t) {
    if (!enforced) return true;
    final m = t.hour * 60 + t.minute;
    return m >= _open && m < _close;
  }

  /// Waktu buka terdekat pada atau setelah [from].
  DateTime nextOpening(DateTime from) {
    if (isOpenAt(from)) return from;
    final todayOpen = DateTime(
      from.year,
      from.month,
      from.day,
      openHour,
      openMinute,
    );
    return from.isBefore(todayOpen)
        ? todayOpen
        : todayOpen.add(const Duration(days: 1));
  }

  String get label {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(openHour)}.${two(openMinute)}-${two(closeHour)}.${two(closeMinute)}';
  }

  static const _byMerchant = <String, StoreHours>{
    'Toko Roti Prima': StoreHours(6, 0, 21, 0),
    'Warung Nasi Uduk': StoreHours(5, 0, 22, 0),
    'Kebun Segar': StoreHours(6, 0, 20, 0),
    'Lapak Buah Kita': StoreHours(7, 0, 21, 0),
  };

  static const _default = StoreHours(6, 0, 21, 0);

  static StoreHours of(String merchantName) =>
      _byMerchant[merchantName] ?? _default;
}
