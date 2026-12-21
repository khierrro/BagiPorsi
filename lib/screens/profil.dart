import 'package:flutter/material.dart';

import '../data/user_profile_store.dart';
import '../design/bagi_porsi_theme.dart';
import '../widgets/claim_scope.dart';
import 'cek_kelayakan.dart';
import 'klaim_saya.dart';
import 'lokasi.dart';
import 'profil_edit.dart';
import 'profil_pages.dart';
import 'restoran_favorit.dart';

class Profil extends StatefulWidget {
  const Profil({super.key, this.profile});
  final UserProfileStore? profile;

  @override
  State<Profil> createState() => _ProfilState();
}

class _ProfilState extends State<Profil> {
  late final _profile = widget.profile ?? UserProfileStore();

  @override
  void dispose() {
    if (widget.profile == null) _profile.dispose();
    super.dispose();
  }

  void _editName() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => ProfilDetailPage(profile: _profile)),
    );
  }

  void _showFavorites() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => RestoranFavoritPage(profile: _profile)),
    );
  }

  void _editLocation() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => LokasiPage(profile: _profile)),
    );
  }

  void _help() {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const PusatBantuanPage()));
  }

  void _about() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const TentangBagiPorsiPage()),
    );
  }

  void _showPoints() {
    final store = ClaimScope.maybeOf(context)?.store;
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => PoinKamuPage(store: store)));
  }

  void _showHistory() => openClaims(context, history: true);

  void _showImpact() {
    final store = ClaimScope.maybeOf(context)?.store;
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => DampakBaikPage(store: store)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final claims = ClaimScope.maybeOf(context)?.store;
    final points = claims?.points ?? 0;
    final rescued = claims?.rescuedPortions ?? 0;
    final wasteLabel = claims?.wasteSavedLabel ?? '0,0 kg';
    final level = claims?.levelTitle ?? 'Pemula Pangan';
    return ListenableBuilder(
      listenable: _profile,
      builder: (context, child) => Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.only(bottom: 28),
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [BagiPorsiColors.mint, BagiPorsiColors.canvas],
                        stops: [0, .45],
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    child: _identityCard(points, rescued, wasteLabel, level),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Material(
                          color: BagiPorsiColors.mint,
                          borderRadius: BorderRadius.circular(16),
                          child: ListTile(
                            onTap: _showImpact,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            title: const Text(
                              'Dampak baikmu',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                            subtitle: Text(
                              rescued == 0
                                  ? 'Mulai dengan satu porsi untuk melihat dampakmu.\nLihat detail dampak →'
                                  : 'Estimasi $wasteLabel makanan terselamatkan dan ${claims?.co2SavedLabel ?? "0,0 kg"} emisi CO₂e dihindari.\nLihat detail dampak →',
                            ),
                          ),
                        ),
                        _groupTitle('Aktivitas'),
                        _menu(
                          'Poin kamu',
                          detail: '$points poin · $level',
                          onTap: _showPoints,
                        ),
                        _menu(
                          'Porsi diselamatkan',
                          detail: '$rescued porsi',
                          onTap: _showImpact,
                        ),
                        _menu(
                          'Panduan cek kelayakan makanan',
                          onTap: () => Navigator.of(context).push<void>(
                            MaterialPageRoute(
                              builder: (_) => const PanduanKelayakanPage(),
                            ),
                          ),
                        ),
                        _menu(
                          'Scan kelayakan makanan',
                          onTap: () => Navigator.of(context).push<void>(
                            MaterialPageRoute(
                              builder: (_) => const ScanKelayakanPage(),
                            ),
                          ),
                        ),
                        _menu('Riwayat pengambilan', onTap: _showHistory),
                        _groupTitle('Tersimpan'),
                        _menu(
                          'Restoran favorit',
                          detail: '${_profile.favorites.length} tersimpan',
                          onTap: _showFavorites,
                        ),
                        _menu(
                          'Lokasi tersimpan',
                          subtitle: _profile.savedLocations.isEmpty
                              ? _profile.location
                              : '${_profile.savedLocations.length} tempat · ${_profile.location ?? ''}',
                          onTap: _editLocation,
                        ),
                        _groupTitle('Bantuan'),
                        _menu('Pusat bantuan', onTap: _help),
                        _menu('Tentang BagiPorsi', onTap: _about),
                        const SizedBox(height: 28),
                        const Center(
                          child: Text(
                            'BagiPorsi · Setiap porsi berarti',
                            style: TextStyle(
                              fontSize: 11,
                              color: BagiPorsiColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _identityCard(
    int points,
    int rescued,
    String wasteLabel,
    String level,
  ) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [
        BoxShadow(
          color: Color(0x08000000),
          blurRadius: 14,
          offset: Offset(0, 4),
        ),
      ],
    ),
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: BagiPorsiColors.green,
              child: Text(
                _profile.name.characters.first.toUpperCase(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _profile.name,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: BagiPorsiColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.eco_outlined,
                        size: 14,
                        color: BagiPorsiColors.green,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          level,
                          style: const TextStyle(
                            fontSize: 12,
                            color: BagiPorsiColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'Edit profil',
              onPressed: _editName,
              style: IconButton.styleFrom(
                backgroundColor: BagiPorsiColors.mint,
                foregroundColor: BagiPorsiColors.green,
              ),
              icon: const Icon(Icons.edit_outlined, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const Divider(height: 1, color: BagiPorsiColors.border),
        const SizedBox(height: 14),
        if (MediaQuery.textScalerOf(context).scale(14) * 21 >
            MediaQuery.sizeOf(context).width - 64)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _stat('$points', 'Poin terkumpul', _showPoints),
              _stat('$rescued', 'Porsi', _showImpact),
              _stat(wasteLabel, 'Food waste', _showImpact),
            ],
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _stat('$points', 'Poin terkumpul', _showPoints)),
              Expanded(child: _stat('$rescued', 'Porsi', _showImpact)),
              Expanded(child: _stat(wasteLabel, 'Food waste', _showImpact)),
            ],
          ),
      ],
    ),
  );

  Widget _stat(String value, String label, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child:
          MediaQuery.textScalerOf(context).scale(14) * 21 >
              MediaQuery.sizeOf(context).width - 64
          ? ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 16,
                        color: BagiPorsiColors.green,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  child: Text(
                    value,
                    key: ValueKey(value),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: BagiPorsiColors.green,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: BagiPorsiColors.muted,
                  ),
                ),
              ],
            ),
    ),
  );

  Widget _groupTitle(String label) => Padding(
    padding: const EdgeInsets.only(top: 26, bottom: 12),
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: BagiPorsiColors.ink,
      ),
    ),
  );

  Widget _menu(
    String title, {
    String? subtitle,
    String? detail,
    required VoidCallback onTap,
  }) => Column(
    children: [
      ListTile(
        contentPadding: EdgeInsets.zero,
        minVerticalPadding: 12,
        title: Text(
          title,
          style: const TextStyle(fontSize: 14, color: BagiPorsiColors.ink),
        ),
        subtitle: (subtitle ?? detail) == null
            ? null
            : Text(
                (subtitle ?? detail)!,
                style: const TextStyle(
                  fontSize: 12,
                  color: BagiPorsiColors.muted,
                ),
              ),
        trailing: const Icon(
          Icons.chevron_right,
          size: 19,
          color: BagiPorsiColors.muted,
        ),
        onTap: onTap,
      ),
      const Divider(height: 1, color: BagiPorsiColors.border),
    ],
  );
}
