/// Contoh keterangan bahan, alergen, dan status halal untuk prototipe.
/// Bukan data toko asli; aplikasi menandainya sebagai data contoh.
class FoodInfo {
  const FoodInfo({
    required this.ingredients,
    required this.allergens,
    required this.halal,
  });

  final String ingredients;

  /// Alergen utama. `null` berarti penjual belum mencantumkannya.
  final List<String>? allergens;

  /// Status halal menurut keterangan penjual. `null` berarti belum dicantumkan.
  final bool? halal;

  static const _byFood = <String, FoodInfo>{
    'Roti Gandum & Croissant': FoodInfo(
      ingredients: 'Tepung gandum, mentega, ragi, gula, garam',
      allergens: ['Gluten', 'Susu', 'Telur'],
      halal: true,
    ),
    'Nasi Uduk Komplit': FoodInfo(
      ingredients: 'Nasi santan, telur dadar, tempe orek, bihun, sambal kacang, bawang goreng',
      allergens: ['Telur', 'Kacang', 'Kedelai'],
      halal: true,
    ),
    'Paket Sayuran Segar': FoodInfo(
      ingredients: 'Bayam, wortel, brokoli, buncis (mentah)',
      allergens: [],
      halal: true,
    ),
    'Paket Buah Campur': FoodInfo(
      ingredients: 'Semangka, melon, nanas, pepaya (potong)',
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
