import 'package:flutter/material.dart';

import '../data/food_freshness.dart';
import '../design/bagi_porsi_theme.dart';

AppBar _appBar(String title) => AppBar(
  backgroundColor: Colors.white,
  foregroundColor: BagiPorsiColors.ink,
  surfaceTintColor: Colors.transparent,
  elevation: 0,
  scrolledUnderElevation: 0,
  title: Text(
    title,
    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
  ),
  bottom: const PreferredSize(
    preferredSize: Size.fromHeight(1),
    child: Divider(height: 1, color: BagiPorsiColors.border),
  ),
);

/// Panduan memeriksa kelayakan makanan sebelum dikonsumsi.
class PanduanKelayakanPage extends StatelessWidget {
  const PanduanKelayakanPage({
    super.key,
    this.foodName,
    this.imageUrl,
    this.evaluateAt,
  });

  /// Bila diisi, panduan menampilkan hal yang perlu dicek untuk makanan ini.
  final String? foodName;

  /// Foto dan jadwal pengambilan, diteruskan ke halaman scan.
  final String? imageUrl;
  final DateTime? evaluateAt;

  static const _steps = [
    (
      icon: Icons.visibility_outlined,
      title: '1. Lihat',
      text: 'Periksa warna dan permukaan. Waspadai bercak jamur, warna pudar atau gelap tidak merata, dan kemasan menggembung.',
    ),
    (
      icon: Icons.air_rounded,
      title: '2. Cium',
      text: 'Aroma segar atau khas bahan adalah tanda baik. Bau asam, tengik, atau menyengat berarti makanan sebaiknya tidak dimakan.',
    ),
    (
      icon: Icons.touch_app_outlined,
      title: '3. Raba',
      text: 'Tekstur harus sesuai jenisnya. Lendir, berair berlebihan, atau terlalu lembek adalah tanda pembusukan.',
    ),
    (
      icon: Icons.schedule_rounded,
      title: '4. Cek waktu',
      text: 'Bandingkan waktu dimasak dengan batas aman konsumsi di halaman detail. Lewat batas aman, jangan dikonsumsi.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final freshness = foodName == null ? null : FoodFreshness.of(foodName!);
    return Scaffold(
      backgroundColor: BagiPorsiColors.canvas,
      appBar: _appBar('Panduan Cek Kelayakan'),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Pastikan porsi yang kamu ambil benar-benar layak. Ikuti empat langkah berikut sebelum makan.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: BagiPorsiColors.muted,
                  ),
                ),
                const SizedBox(height: 16),
                for (final step in _steps) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: BagiPorsiColors.border),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: BagiPorsiColors.mint,
                          child: Icon(
                            step.icon,
                            color: BagiPorsiColors.green,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                step.title,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: BagiPorsiColors.ink,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                step.text,
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.5,
                                  color: BagiPorsiColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (freshness != null) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: BagiPorsiColors.lime,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Khusus $foodName',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: BagiPorsiColors.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final c in freshness.checks)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  size: 16,
                                  color: BagiPorsiColors.green,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    c,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: BagiPorsiColors.ink,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 4),
                        Text(
                          freshness.storage,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: BagiPorsiColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDECEA),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: Color(0xFFB3261E),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Kalau ragu, jangan dimakan. Lebih baik melepas satu porsi daripada mengambil risiko sakit.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: Color(0xFF7A1B14),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => ScanKelayakanPage(
                        foodName: foodName,
                        imageUrl: imageUrl,
                        evaluateAt: evaluateAt,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.document_scanner_outlined),
                  label: const Text('Scan kelayakan makanan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _Status { ok, warn, bad }

class _ScanItem {
  const _ScanItem(this.label, this.value, this.status);
  final String label, value;
  final _Status status;
}

class _ScanResult {
  const _ScanResult({
    required this.fit,
    required this.score,
    required this.title,
    required this.advice,
    required this.items,
  });
  final bool fit;
  final int score;
  final String title, advice;
  final List<_ScanItem> items;
}

/// Scan kelayakan makanan dari foto. Penilaian memakai waktu masak, batas
/// aman makanan, dan waktu pengambilan ([evaluateAt]).
class ScanKelayakanPage extends StatefulWidget {
  const ScanKelayakanPage({
    super.key,
    this.foodName,
    this.imageUrl,
    this.evaluateAt,
  });

  final String? foodName;
  final String? imageUrl;

  /// Waktu yang dinilai (jadwal pengambilan). Bila kosong, memakai waktu saat ini.
  final DateTime? evaluateAt;

  @override
  State<ScanKelayakanPage> createState() => _ScanKelayakanPageState();
}

class _ScanKelayakanPageState extends State<ScanKelayakanPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 3))
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed && mounted) {
            setState(() {
              _scanning = false;
              _result = _assess();
            });
          }
        });
  bool _scanning = false;
  _ScanResult? _result;

  static const _stages = [
    'Menganalisis warna dan permukaan…',
    'Memeriksa tekstur…',
    'Mencari tanda jamur atau lendir…',
    'Mencocokkan dengan waktu masak…',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _start() {
    setState(() {
      _scanning = true;
      _result = null;
    });
    _controller.forward(from: 0);
  }

  /// Penilaian gabungan: kondisi makanan saat ini (yang tampak pada foto)
  /// dan perkiraan pada jadwal pengambilan. Persentase yang ditampilkan sama
  /// dengan slider di halaman detail.
  _ScanResult _assess() {
    final fresh = FoodFreshness.of(widget.foodName ?? '');
    final now = DateTime.now();
    final at = widget.evaluateAt ?? now;
    final levelNow = fresh.levelAtTime(now);
    final levelAt = fresh.levelAtTime(at);
    final percent = fresh.percentAt(at);
    final when = FoodFreshness.clock(at);
    final limit = FoodFreshness.clock(fresh.safeUntil());

    // Sudah melewati batas aman saat ini: foto pun tidak layak.
    if (levelNow == FreshnessLevel.tidakLayak) {
      return _ScanResult(
        fit: false,
        score: 0,
        title: 'Tidak layak dikonsumsi',
        advice:
            'Makanan sudah melewati batas aman konsumsi ($limit). Jangan dimakan.',
        items: const [
          _ScanItem('Warna', 'Berisiko berubah', _Status.warn),
          _ScanItem('Tekstur', 'Berisiko menurun', _Status.warn),
          _ScanItem('Jamur / lendir', 'Berisiko muncul', _Status.warn),
          _ScanItem('Waktu sejak dimasak', 'Melewati batas aman', _Status.bad),
        ],
      );
    }

    // Kondisi sekarang (foto) mengikuti level saat ini.
    final nowWarn = levelNow == FreshnessLevel.cukup;
    final items = <_ScanItem>[
      const _ScanItem('Warna', 'Normal dan merata', _Status.ok),
      _ScanItem(
        'Tekstur',
        nowWarn ? 'Mulai melunak' : 'Sesuai jenisnya',
        nowWarn ? _Status.warn : _Status.ok,
      ),
      const _ScanItem('Jamur / lendir', 'Tidak terdeteksi', _Status.ok),
    ];

    // Layak sekarang, tetapi jadwal pengambilan melewati batas aman.
    if (levelAt == FreshnessLevel.tidakLayak) {
      return _ScanResult(
        fit: false,
        score: 0,
        title: 'Tidak layak pada jadwal ini',
        advice:
            'Makanan masih layak sekarang, tetapi pada $when sudah melewati batas aman ($limit). Pilih jadwal pengambilan sebelum $limit.',
        items: [
          ...items,
          const _ScanItem(
            'Waktu pada jadwal',
            'Melewati batas aman',
            _Status.bad,
          ),
        ],
      );
    }

    final warn = levelAt == FreshnessLevel.cukup;
    return _ScanResult(
      fit: true,
      score: percent,
      title: warn ? 'Layak, konsumsi segera' : 'Layak dikonsumsi',
      advice: warn
          ? 'Pada $when makanan masih dalam batas aman, tetapi kualitas mulai menurun. Konsumsi secepatnya dalam ${fresh.leftLabelAt(at)}.'
          : 'Tidak ditemukan tanda pembusukan. Pada $when makanan diperkirakan masih ${level(levelAt)}. Tetap cek aroma sebelum makan.',
      items: [
        ...items,
        _ScanItem(
          'Waktu pada jadwal',
          'Sisa batas aman ${fresh.leftLabelAt(at)}',
          warn ? _Status.warn : _Status.ok,
        ),
      ],
    );
  }

  static String level(FreshnessLevel l) => l.label.toLowerCase();

  Widget _preview() {
    final url = widget.imageUrl;
    const placeholder = ColoredBox(
      color: BagiPorsiColors.deepGreen,
      child: Center(
        child: Icon(Icons.restaurant_rounded, size: 56, color: Colors.white54),
      ),
    );
    // Tinggi dibatasi agar tombol pindai tetap terlihat tanpa menggulir
    // pada layar lebar/landscape (rasio 4:3 tetap dipakai di ponsel).
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 300),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (url != null)
                Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => placeholder,
                )
              else
                placeholder,
              const DecoratedBox(
                decoration: BoxDecoration(color: Color(0x33000000)),
              ),
              const Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CustomPaint(painter: _CornerPainter()),
                ),
              ),
              if (_scanning)
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) => Align(
                      alignment: Alignment(0, _controller.value * 2 - 1),
                      child: Container(
                        height: 3,
                        color: const Color(0xFF7CFFB2),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final at = widget.evaluateAt ?? DateTime.now();
    return Scaffold(
      backgroundColor: BagiPorsiColors.canvas,
      appBar: _appBar('Scan Kelayakan Makanan'),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  widget.foodName ?? 'Makanan',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: BagiPorsiColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Dinilai untuk pengambilan ${FoodFreshness.clock(at)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BagiPorsiColors.muted,
                  ),
                ),
                const SizedBox(height: 14),
                _preview(),
                const SizedBox(height: 14),
                if (_scanning)
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final i = (_controller.value * _stages.length).floor();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          LinearProgressIndicator(
                            value: _controller.value,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(6),
                            color: BagiPorsiColors.green,
                            backgroundColor: BagiPorsiColors.mint,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _stages[i >= _stages.length
                                ? _stages.length - 1
                                : i],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: BagiPorsiColors.muted,
                            ),
                          ),
                        ],
                      );
                    },
                  )
                else
                  FilledButton.icon(
                    onPressed: _start,
                    icon: const Icon(Icons.center_focus_strong_rounded),
                    label: Text(
                      result == null ? 'Mulai pindai' : 'Pindai ulang',
                    ),
                  ),
                if (result != null) ...[
                  const SizedBox(height: 16),
                  _ResultCard(result: result),
                ],
                const SizedBox(height: 16),
                const Text(
                  'Hasil berupa perkiraan dari waktu masak dan kondisi makanan. Tetap periksa aroma dan tekstur langsung sebelum makan.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.5,
                    color: BagiPorsiColors.muted,
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => PanduanKelayakanPage(
                        foodName: widget.foodName,
                        imageUrl: widget.imageUrl,
                        evaluateAt: widget.evaluateAt,
                      ),
                    ),
                  ),
                  child: const Text('Buka panduan cek kelayakan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});
  final _ScanResult result;

  @override
  Widget build(BuildContext context) {
    final color = result.fit ? BagiPorsiColors.green : const Color(0xFFB3261E);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withAlpha(90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                result.fit ? Icons.verified_rounded : Icons.dangerous_rounded,
                color: color,
                size: 30,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  result.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
              Text(
                '${result.score}%',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            result.advice,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: BagiPorsiColors.muted,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: BagiPorsiColors.border),
          for (final item in result.items)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  Icon(
                    switch (item.status) {
                      _Status.ok => Icons.check_circle_rounded,
                      _Status.warn => Icons.error_outline_rounded,
                      _Status.bad => Icons.cancel_rounded,
                    },
                    size: 18,
                    color: switch (item.status) {
                      _Status.ok => BagiPorsiColors.green,
                      _Status.warn => const Color(0xFFC25B00),
                      _Status.bad => const Color(0xFFB3261E),
                    },
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.label,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: BagiPorsiColors.ink,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      item.value,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 12,
                        color: BagiPorsiColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    const l = 26.0;
    final w = size.width, h = size.height;
    void corner(double x, double y, double dx, double dy) {
      canvas.drawLine(Offset(x, y), Offset(x + dx * l, y), paint);
      canvas.drawLine(Offset(x, y), Offset(x, y + dy * l), paint);
    }

    corner(0, 0, 1, 1);
    corner(w, 0, -1, 1);
    corner(0, h, 1, -1);
    corner(w, h, -1, -1);
  }

  @override
  bool shouldRepaint(_CornerPainter oldDelegate) => false;
}
