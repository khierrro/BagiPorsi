import 'package:flutter/material.dart';

import '../data/food_info.dart';
import '../design/bagi_porsi_theme.dart';

/// Bahan, alergen, dan status halal makanan.
class FoodInfoCard extends StatelessWidget {
  const FoodInfoCard({super.key, required this.foodName});

  final String foodName;

  @override
  Widget build(BuildContext context) {
    final info = FoodInfo.of(foodName);
    final allergens = info.allergens;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: BagiPorsiColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Data contoh · tanyakan ke toko sebelum mengambil',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: BagiPorsiColors.orange,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Bahan',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: BagiPorsiColors.muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            info.ingredients,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: BagiPorsiColors.ink,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Alergen',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: BagiPorsiColors.muted,
            ),
          ),
          const SizedBox(height: 6),
          if (allergens == null)
            const Text(
              'Belum dicantumkan penjual. Tanyakan lewat Chat sebelum mengambil.',
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: BagiPorsiColors.muted,
              ),
            )
          else if (allergens.isEmpty)
            const Text(
              'Tidak ada alergen utama yang dicantumkan penjual.',
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: BagiPorsiColors.muted,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in allergens)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE9D6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Mengandung $a',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF944000),
                      ),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(
                info.halal == true
                    ? Icons.verified_outlined
                    : Icons.help_outline_rounded,
                size: 18,
                color: info.halal == true
                    ? BagiPorsiColors.green
                    : BagiPorsiColors.muted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  info.halal == true
                      ? 'Halal menurut data contoh penjual'
                      : 'Status halal belum dicantumkan',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: BagiPorsiColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Hasil scan foto dari toko. Pembeli hanya membaca; toko yang memindai.
class StoreScanCard extends StatelessWidget {
  const StoreScanCard({super.key, required this.foodName});

  final String foodName;

  @override
  Widget build(BuildContext context) {
    final note = FoodInfo.of(foodName).scanNote;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: BagiPorsiColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Data contoh · hasil scan dari toko',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: BagiPorsiColors.orange,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            note ?? 'Hasil scan belum tersedia dari toko.',
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: BagiPorsiColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Foto tidak dapat memastikan keamanan makanan atau mendeteksi alergen.',
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: BagiPorsiColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
