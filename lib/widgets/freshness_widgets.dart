import 'package:flutter/material.dart';

import '../data/food_freshness.dart';
import '../design/bagi_porsi_theme.dart';

/// Label kecil tingkat keamanan makanan (Segar / Baik / Cukup).
class FreshnessBadge extends StatelessWidget {
  const FreshnessBadge({super.key, required this.level, this.compact = false});

  final FreshnessLevel level;
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: compact ? 7 : 9, vertical: 3),
    decoration: BoxDecoration(
      color: level.background,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(level.icon, size: compact ? 11 : 13, color: level.color),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            level.label,

            style: TextStyle(
              fontSize: compact ? 10 : 11,
              fontWeight: FontWeight.w800,
              color: level.color,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Satu baris ringkas: badge level + batas konsumsi (mengikuti jam akses).
class FreshnessLine extends StatelessWidget {
  const FreshnessLine({super.key, required this.foodName});

  final String foodName;

  @override
  Widget build(BuildContext context) {
    final f = FoodFreshness.of(foodName);
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FreshnessBadge(level: f.level, compact: true),
        Text(
          f.level == FreshnessLevel.tidakLayak
              ? 'Batas konsumsi terlewati'
              : 'Sisa ${f.leftLabelAt(DateTime.now())} · sebelum ${FoodFreshness.clock(f.safeUntil())}',
          style: const TextStyle(fontSize: 11, color: BagiPorsiColors.muted),
        ),
      ],
    );
  }
}

/// Kartu informasi keamanan pangan pada halaman detail makanan.
///
/// Persentase kelayakan dihitung pada waktu pengambilan ([evaluateAt]) yang
/// dipilih pengguna, bukan pada waktu saat ini.
class FreshnessPanel extends StatelessWidget {
  const FreshnessPanel({
    super.key,
    required this.foodName,
    required this.evaluateAt,
  });

  final String foodName;
  final DateTime evaluateAt;

  @override
  Widget build(BuildContext context) {
    final f = FoodFreshness.of(foodName);
    final level = f.levelAtTime(evaluateAt);
    final percent = f.percentAt(evaluateAt);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: BagiPorsiColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: level.background,
                child: Icon(level.icon, color: level.color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level keamanan: ${level.label}',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: level.color,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      level.description,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: BagiPorsiColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$percent%',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: level.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Estimasi kesegaran saat diambil',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: BagiPorsiColors.ink,
            ),
          ),
          // Bar statis tanpa pegangan bulat, supaya tidak terkesan bisa digeser.
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Semantics(
              label: 'Tingkat kelayakan',
              value: '$percent persen layak',
              child: ExcludeSemantics(
                child: ClipRRect(
                  key: const ValueKey('freshness-bar'),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    height: 8,
                    color: BagiPorsiColors.border,
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: percent / 100,
                      heightFactor: 1,
                      child: ColoredBox(color: level.color),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Wrap: label sisa waktu turun ke baris baru bila layar sempit atau
          // teks diperbesar, sehingga tanggal tidak terpotong.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 2,
            children: [
              Text(
                FoodFreshness.clock(evaluateAt),
                style: const TextStyle(
                  fontSize: 11,
                  color: BagiPorsiColors.muted,
                ),
              ),
              Text(
                level == FreshnessLevel.tidakLayak
                    ? f.leftLabelAt(evaluateAt)
                    : 'Sisa waktu ${f.leftLabelAt(evaluateAt)}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: level.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _row(
            Icons.event_available_outlined,
            'Konsumsi sebelum',
            FoodFreshness.clock(f.safeUntil()),
          ),
          _row(Icons.kitchen_outlined, 'Penyimpanan', f.storage),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: BagiPorsiColors.green),
        const SizedBox(width: 8),
        Expanded(
          flex: 4,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: BagiPorsiColors.muted),
          ),
        ),
        Expanded(
          flex: 5,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: BagiPorsiColors.ink,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Pemilih jadwal pengambilan di Checkout: tanggal (DatePicker) dan jam
/// (TimePicker) dipilih sendiri oleh pengguna, dibatasi sampai batas aman.
class PickupScheduleCard extends StatelessWidget {
  const PickupScheduleCard({
    super.key,
    required this.pickupAt,
    required this.safeUntil,
    required this.onChanged,
    this.error,
    this.hoursLabel,
  });

  /// Jam buka toko, misalnya "06.00-21.00".
  final String? hoursLabel;

  final DateTime pickupAt, safeUntil;
  final ValueChanged<DateTime> onChanged;
  final String? error;

  static DateTime _dateOnly(DateTime t) => DateTime(t.year, t.month, t.day);

  Future<void> _pickDate(BuildContext context) async {
    final today = _dateOnly(DateTime.now());
    final last = _dateOnly(safeUntil).isBefore(today)
        ? today
        : _dateOnly(safeUntil);
    var initial = _dateOnly(pickupAt);
    if (initial.isBefore(today)) initial = today;
    if (initial.isAfter(last)) initial = last;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: last,
      helpText: 'Pilih tanggal pengambilan',
    );
    if (date == null) return;
    onChanged(
      DateTime(date.year, date.month, date.day, pickupAt.hour, pickupAt.minute),
    );
  }

  Future<void> _pickTime(BuildContext context) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(pickupAt),
      helpText: 'Pilih jam pengambilan',
      // Format 24 jam (14.30) agar sama dengan jam di seluruh aplikasi.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time == null) return;
    onChanged(
      DateTime(
        pickupAt.year,
        pickupAt.month,
        pickupAt.day,
        time.hour,
        time.minute,
      ),
    );
  }

  String _date(DateTime t) =>
      '${t.day.toString().padLeft(2, '0')}/${t.month.toString().padLeft(2, '0')}/${t.year}';
  String _time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: error == null ? BagiPorsiColors.border : const Color(0xFFB3261E),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            // Tanggal lebih panjang dari jam: diberi ruang lebih agar tidak
            // terpotong ke baris kedua di layar sempit.
            Expanded(
              flex: 3,
              child: _field(
                context,
                label: 'Tanggal',
                value: _date(pickupAt),
                icon: Icons.calendar_today_outlined,
                onTap: () => _pickDate(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: _field(
                context,
                label: 'Jam',
                value: _time(pickupAt),
                icon: Icons.schedule_rounded,
                onTap: () => _pickTime(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          error ??
              'Makanan ini layak dikonsumsi hingga ${FoodFreshness.clock(safeUntil)}.${hoursLabel == null ? '' : ' Toko buka $hoursLabel.'}',
          style: TextStyle(
            fontSize: 12,
            height: 1.4,
            color: error == null
                ? BagiPorsiColors.muted
                : const Color(0xFFB3261E),
            fontWeight: error == null ? FontWeight.w400 : FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  Widget _field(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) => Material(
    color: BagiPorsiColors.canvas,
    borderRadius: BorderRadius.circular(14),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 18, color: BagiPorsiColors.green),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: BagiPorsiColors.muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: BagiPorsiColors.ink,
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
  );
}

/// Waktu produksi makanan dari toko (hanya informasi, tidak bisa diubah).
class ProductionTimeCard extends StatelessWidget {
  const ProductionTimeCard({
    super.key,
    required this.producedAt,
    required this.safeUntil,
    required this.process,
    this.error,
  });

  final DateTime producedAt, safeUntil;

  /// Cara makanan dibuat, misalnya "Dipanggang" atau "Dimasak".
  final String process;
  final String? error;

  String _date(DateTime t) =>
      '${t.day.toString().padLeft(2, '0')}/${t.month.toString().padLeft(2, '0')}/${t.year}';
  String _time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: error == null ? BagiPorsiColors.border : const Color(0xFFB3261E),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            // Tanggal lebih panjang dari jam: diberi ruang lebih agar tidak
            // terpotong ke baris kedua di layar sempit.
            Expanded(
              flex: 3,
              child: _field(
                label: 'Tanggal',
                value: _date(producedAt),
                icon: Icons.calendar_today_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: _field(
                label: 'Jam',
                value: _time(producedAt),
                icon: Icons.schedule_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          error ??
              '$process oleh toko. Layak dikonsumsi hingga ${FoodFreshness.clock(safeUntil)}.',
          style: TextStyle(
            fontSize: 12,
            height: 1.4,
            color: error == null
                ? BagiPorsiColors.muted
                : const Color(0xFFB3261E),
            fontWeight: error == null ? FontWeight.w400 : FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  Widget _field({
    required String label,
    required String value,
    required IconData icon,
  }) => Semantics(
    label: '$label produksi',
    value: value,
    child: ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: BagiPorsiColors.canvas,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: BagiPorsiColors.green),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: BagiPorsiColors.muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: BagiPorsiColors.ink,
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
  );
}

/// Ringkasan food waste yang telah dikurangi pengguna.
class FoodWasteSummary extends StatelessWidget {
  const FoodWasteSummary({
    super.key,
    required this.kgLabel,
    required this.portions,
    this.onTap,
  });

  final String kgLabel;
  final int portions;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: BagiPorsiColors.lime,
    borderRadius: BorderRadius.circular(16),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 20,
              backgroundColor: Colors.white,
              child: Icon(
                Icons.recycling_rounded,
                color: BagiPorsiColors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    portions == 0
                        ? 'Belum ada food waste yang kamu kurangi'
                        : '$kgLabel food waste kamu kurangi',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: BagiPorsiColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    portions == 0
                        ? 'Totalnya bertambah setiap porsi selesai diambil.'
                        : 'dari $portions porsi yang diselamatkan (estimasi)',
                    style: const TextStyle(
                      fontSize: 12,
                      color: BagiPorsiColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(Icons.chevron_right, color: BagiPorsiColors.muted),
          ],
        ),
      ),
    ),
  );
}
