/// Contoh keterangan bahan, alergen, dan status halal untuk prototipe.
/// Bukan data toko asli; aplikasi menandainya sebagai data contoh.
class FoodInfo {
  const FoodInfo({
    required this.ingredients,
    required this.allergens,
    required this.halal,
    this.scanNote,
  });

  final String ingredients;

  /// Alergen utama. `null` berarti penjual belum mencantumkannya.
  final List<String>? allergens;

  /// Status halal menurut keterangan penjual. `null` berarti belum dicantumkan.
  final bool? halal;

  /// Catatan contoh hasil scan foto oleh toko. `null` berarti belum tersedia.
  final String? scanNote;

  static const _byFood = <String, FoodInfo>{
    'Roti Gandum & Croissant': FoodInfo(
      scanNote: 'Permukaan roti kecokelatan dan kering. Tidak tampak bercak pada bagian yang terlihat.',
      ingredients: 'Tepung gandum, mentega, telur, ragi, gula, garam, biji bunga matahari, wijen',
      allergens: ['Gluten', 'Susu', 'Telur', 'Wijen'],
      halal: true,
    ),
    'Nasi Uduk Komplit': FoodInfo(
      scanNote: 'Warna nasi dan lauk merata. Sebagian lauk tertutup kerupuk sehingga tidak terlihat pada foto.',
      ingredients: 'Nasi santan, telur balado, tempe goreng, bihun, sambal kacang, kerupuk',
      allergens: ['Telur', 'Kacang', 'Kedelai'],
      halal: true,
    ),
    'Paket Sayuran Segar': FoodInfo(
      scanNote: 'Daun tampak hijau. Tidak tampak bagian layu pada permukaan.',
      ingredients:
          'Bayam, wortel, tomat, timun, lobak, paprika, kol ungu (mentah)',
      allergens: [],
      halal: true,
    ),
    'Paket Buah Campur': FoodInfo(
      scanNote: 'Warna buah tampak merata pada bagian yang terlihat.',
      ingredients: 'Anggur, mangga, nanas, kiwi, apel, belimbing',
      allergens: [],
      halal: true,
    ),
  };

  static const _unknown = FoodInfo(
    ingredients: 'Belum dicantumkan penjual',
    allergens: null,
    halal: null,
  );

  static FoodInfo of(String foodName) => _byFood[foodName] ?? _unknown;
}
