import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

/// Hasil analisis warna sederhana dari foto makanan yang diunggah.
///
/// Ini simulasi: penilaian memakai statistik warna piksel (pencahayaan,
/// bercak gelap, dan warna hijau-keabuan yang mirip jamur), bukan model AI.
class PhotoCheck {
  const PhotoCheck({
    this.lowDetail = false,
    required this.brightness,
    required this.darkSpotRatio,
    required this.moldRatio,
  });

  /// Rata-rata kecerahan 0..1.
  final double brightness;

  /// Porsi piksel yang jauh lebih gelap dari kecerahan umum foto (0..1).
  final double darkSpotRatio;

  /// Porsi piksel hijau/biru-keabuan kusam, warna khas jamur (0..1).
  final double moldRatio;

  final bool lowDetail;
  bool get tooDark => brightness < 0.18;
  bool get tooBright => brightness > 0.93;
  bool get unclear => tooDark || tooBright;

  PhotoLevel get darkSpots => darkSpotRatio > 0.35
      ? PhotoLevel.bad
      : darkSpotRatio > 0.18
      ? PhotoLevel.warn
      : PhotoLevel.ok;

  PhotoLevel get mold => moldRatio > 0.2
      ? PhotoLevel.bad
      : moldRatio > 0.08
      ? PhotoLevel.warn
      : PhotoLevel.ok;

  /// Pengurang skor kelayakan berdasarkan temuan pada foto.
  int get penalty =>
      (darkSpots == PhotoLevel.warn ? 10 : 0) +
      (mold == PhotoLevel.warn ? 20 : 0);

  /// Menganalisis piksel RGBA (4 byte per piksel).
  static PhotoCheck fromRgba(Uint8List rgba) {
    final count = rgba.length ~/ 4;
    if (count == 0) {
      return const PhotoCheck(brightness: 0, darkSpotRatio: 0, moldRatio: 0);
    }
    final values = List<double>.filled(count, 0);
    var sum = 0.0;
    var moldy = 0;
    for (var i = 0; i < count; i++) {
      final r = rgba[i * 4] / 255;
      final g = rgba[i * 4 + 1] / 255;
      final b = rgba[i * 4 + 2] / 255;
      final max = math.max(r, math.max(g, b));
      final min = math.min(r, math.min(g, b));
      final value = max;
      final saturation = max == 0 ? 0.0 : (max - min) / max;
      values[i] = value;
      sum += value;
      if (max - min > 0.02) {
        double hue;
        if (max == r) {
          hue = 60 * (((g - b) / (max - min)) % 6);
        } else if (max == g) {
          hue = 60 * (((b - r) / (max - min)) + 2);
        } else {
          hue = 60 * (((r - g) / (max - min)) + 4);
        }
        if (hue < 0) hue += 360;
        // Jamur umumnya hijau/biru-keabuan dan kusam; sayuran segar lebih
        // jenuh warnanya sehingga tidak ikut terhitung.
        if (hue >= 70 &&
            hue <= 200 &&
            saturation >= 0.1 &&
            saturation <= 0.38 &&
            value >= 0.2 &&
            value <= 0.75) {
          moldy++;
        }
      }
    }
    final mean = sum / count;
    // Very low variation in neighbouring samples can indicate blur or a blank photo.
    var contrast = 0.0;
    for (var i = 1; i < count; i++) {
      contrast += (values[i] - values[i - 1]).abs();
    }

    final sorted = [...values]..sort();
    final median = sorted[count ~/ 2];
    final darkLimit = median * 0.45;
    final dark = values.where((v) => v < darkLimit).length;
    return PhotoCheck(
      lowDetail: contrast / count < .008,
      brightness: mean,
      darkSpotRatio: dark / count,
      moldRatio: moldy / count,
    );
  }

  /// Mengecilkan foto lalu menganalisis warnanya.
  static Future<PhotoCheck> analyze(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 64);
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );
    frame.image.dispose();
    codec.dispose();
    return fromRgba(data!.buffer.asUint8List());
  }
}

enum PhotoLevel { ok, warn, bad }
