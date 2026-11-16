import 'dart:math' as math;
import 'package:flutter/material.dart';
// import 'package:image_viewer_2/editor/edit_models.dart';

const double _deg = math.pi / 180;

// All editor state lives here. Nothing touches the original file: the
// photo is displayed through a ColorFilter matrix + a Matrix4 transform,
// and everything is baked into pixels only when you press Save
class EditController extends ChangeNotifier {
  // Color adjustments 
  double brightness = 0; // -1..1
  double contrast = 0; // -1..1
  double saturation = 0; // -1..1
  double hue = 0; // -180..180 degrees
  double temperature = 0; // -1 (cool) .. 1 (warm)
  double tint = 0; // -1 (green) .. 1 (magenta)
  double exposure = 0; // -2..2 EV
  double gamma = 1; // 0.5..2.4
  double opacity = 1; // 0..1

  // Goemetry 
  int quarterTurns = 0; // 90° steps
  double rotation = 0; // free angle, degrees
  double straighten = 0; // small tilt, degrees
  bool flipH = false; // horzontal
  bool flipV = false; // vertical
  bool fillFrame = false; // auto-zoom so rotation leaves no empty corners
  bool lockScale = true;
  double scaleX = 1;
  double scaleY = 1;
  double skewX = 0; // degrees
  double skewY = 0; // degrees
  double perspX = 0; // tilt around the X axis, degrees
  double perspY = 0; // tilt around the Y axis, degrees

  // Crop 
  // Crop rectangle, normalized (0..1) to the on-screen composition.
  Rect crop = const Rect.fromLTWH(0, 0, 1, 1);

  // Locked width/height ratio in pixels, or null for free cropping.
  double? cropAspect;

  bool get hasCrop =>
      crop.left > 0.0005 ||
      crop.top > 0.0005 ||
      crop.right < 0.9995 ||
      crop.bottom < 0.9995;

  /// Mutate state and notify in one call: `c.change(() => c.hue = v)`.
  void change(VoidCallback fn) {
    fn();
    notifyListeners();
  }

  void touch() => notifyListeners();

  // ====================== COLOR MATRIX ========================
  //
  // Every adjustment is a 5x5 matrix; they are multiplied into ONE matrix
  // so a single ColorFilter does all the work. Offsets are kept in 0..1
  // while multiplying and scaled to 0..255 at the end (that is what
  // Flutter's ColorFilter.matrix expects)

  static const List<double> _identity = [
    1, 0, 0, 0, 0, 
    0, 1, 0, 0, 0,
    0, 0, 1, 0, 0,
    0, 0, 0, 1, 0,
    0, 0, 0, 0, 1,
  ];

  static List<double> _mul(List<double> a, List<double> b) {
    final out = List<double>.filled(25, 0);
    for (var i = 0; i < 5; i++) {
      for (var j = 0; j < 5; j++) {
        var s = 0.0;
        for (var k = 0; k < 5; k++) {
          s += a[i * 5 + k] * b[k * 5 + j];
        }
        out[i * 5 + j] = s;
      }
    }
    return out;
  }

  static List<double> _gain(double r, double g, double b, [double a = 1]) => [
        r, 0, 0, 0, 0, //
        0, g, 0, 0, 0,
        0, 0, b, 0, 0,
        0, 0, 0, a, 0,
        0, 0, 0, 0, 1,
      ];

  // True when any matrix-based adjustment is active (gamma is separate)
  bool get hasColorChanges =>
      brightness != 0 ||
      contrast != 0 ||
      saturation != 0 ||
      hue != 0 ||
      temperature != 0 ||
      tint != 0 ||
      exposure != 0 ||
      opacity < 1;

  List<double> get colorMatrix {

    // here t is indentity matrix
    var t = List<double>.of(_identity);
    void apply(List<double> op) => t = _mul(op, t);

    // exposure: multiply by 2^EV
    if (exposure != 0) {
      final k = math.pow(2, exposure).toDouble();
      apply(_gain(k, k, k));
    }

    // brightness: add (max ±50%)
    if (brightness != 0) {
      final b = brightness * 0.5;
      apply([
        1, 0, 0, 0, b, //
        0, 1, 0, 0, b,
        0, 0, 1, 0, b,
        0, 0, 0, 1, 0,
        0, 0, 0, 0, 1,
      ]);
    }

    // contrast: scale around mid-grey
    if (contrast != 0) {
      final f = 1 + contrast;
      final o = 0.5 * (1 - f);
      apply([
        f, 0, 0, 0, o, //
        0, f, 0, 0, o,
        0, 0, f, 0, o,
        0, 0, 0, 1, 0,
        0, 0, 0, 0, 1,
      ]);
    }

    // saturation (Rec.709 luma weights)
    if (saturation != 0) {
      final s = 1 + saturation;
      const lr = 0.2126, lg = 0.7152, lb = 0.0722;
      apply([
        lr * (1 - s) + s, lg * (1 - s), lb * (1 - s), 0, 0, //
        lr * (1 - s), lg * (1 - s) + s, lb * (1 - s), 0, 0,
        lr * (1 - s), lg * (1 - s), lb * (1 - s) + s, 0, 0,
        0, 0, 0, 1, 0,
        0, 0, 0, 0, 1,
      ]);
    }

    // hue rotation (same matrix as SVG feColorMatrix hueRotate)
    if (hue != 0) {
      final c = math.cos(hue * _deg), s = math.sin(hue * _deg);
      apply([
        0.213 + c * 0.787 - s * 0.213,
        0.715 - c * 0.715 - s * 0.715,
        0.072 - c * 0.072 + s * 0.928,
        0, 0, //
        0.213 - c * 0.213 + s * 0.143,
        0.715 + c * 0.285 + s * 0.140,
        0.072 - c * 0.072 - s * 0.283,
        0, 0,
        0.213 - c * 0.213 - s * 0.787,
        0.715 - c * 0.715 + s * 0.715,
        0.072 + c * 0.928 + s * 0.072,
        0, 0,
        0, 0, 0, 1, 0,
        0, 0, 0, 0, 1,
      ]);
    }

    // temperature: warm = more red , cold = more blue
    if (temperature != 0) {
      apply(_gain(
        1 + 0.22 * temperature,
        1 + 0.04 * temperature,
        1 - 0.22 * temperature,
      ));
    }

    // tint: positive = magenta (less green), negative = green
    if (tint != 0) {
      apply(_gain(1 + 0.08 * tint, 1 - 0.20 * tint, 1 + 0.08 * tint));
    }

    // opacity: scale alpha (transprency)
    if (opacity < 1) apply(_gain(1, 1, 1, opacity));

    final out = List<double>.filled(20, 0);
    for (var r = 0; r < 4; r++) {
      for (var c = 0; c < 4; c++) {
        out[r * 5 + c] = t[r * 5 + c];
      }
      out[r * 5 + 4] = t[r * 5 + 4] * 255;
    }
    return out;
  }

  ColorFilter get colorFilter => ColorFilter.matrix(colorMatrix);

  /// A colour matrix can only draw straight lines, so it cannot do a gamma
  /// curve. Instead the photo is drawn a second time on top of itself:
  /// "screen" brightens the mid-tones (gamma > 1), "multiply" darkens them
  /// (gamma < 1), and the blend strength is chosen so mid-grey lands exactly
  /// where a real gamma curve would put it. Black and white never move.
  ({BlendMode mode, double alpha})? get gammaBlend {
    if ((gamma - 1).abs() < 0.001) return null;
    final target = math.pow(0.5, 1 / gamma).toDouble();
    if (gamma > 1) {
      return (
        mode: BlendMode.screen,
        alpha: (4 * (target - 0.5)).clamp(0.0, 1.0).toDouble(),
      );
    }
    return (
      mode: BlendMode.multiply,
      alpha: (4 * (0.5 - target)).clamp(0.0, 1.0).toDouble(),
    );
  }

  // ═════════════════════════ GEOMETRY ═════════════════════════

  /// Scale needed so a rotated photo still covers the whole stage.
  double _fillScale(Size s) {
    var t = (rotation + straighten).abs() % 180 * _deg;
    if (t > math.pi / 2) t = math.pi - t;
    final c = math.cos(t), sn = math.sin(t);
    return math.max(
      (s.width * c + s.height * sn) / s.width,
      (s.width * sn + s.height * c) / s.height,
    );
  }

  /// Matrix applied to the photo around the stage center.
  /// Order (first to last on a point): rotate → skew → scale/flip → tilt.
  /// Flip and scale come AFTER rotation, so "flip horizontal" always
  /// mirrors what you see on screen.
  Matrix4 photoMatrix(Size stage) {
    final m = Matrix4.identity();

    if (perspX != 0 || perspY != 0) {
      m.setEntry(3, 2, 0.8 / math.max(stage.width, stage.height));
      m.rotateX(perspX * _deg);
      m.rotateY(perspY * _deg);
    }

    var sx = scaleX, sy = scaleY;
    if (fillFrame) {
      final k = _fillScale(stage);
      sx *= k;
      sy *= k;
    }
    m.multiply(Matrix4.diagonal3Values(flipH ? -sx : sx, flipV ? -sy : sy, 1));

    if (skewX != 0 || skewY != 0) {
      final k = Matrix4.identity()
        ..setEntry(0, 1, math.tan(skewX * _deg))
        ..setEntry(1, 0, math.tan(skewY * _deg));
      m.multiply(k);
    }

    m.rotateZ((quarterTurns * 90 + rotation + straighten) * _deg);
    return m;
  }

  void rotate90(int dir) =>
      change(() => quarterTurns = (quarterTurns + dir) % 4);

  // ═════════════════════════ CROP ═════════════════════════

  static const double _minCrop = 0.05; // smallest side, fraction of stage

  /// Picks a ratio (w/h) or free (null) and fits the biggest centered
  /// rectangle with that ratio. [stage] is the composition's pixel size.
  void setCropAspect(double? ratio, Size stage) {
    cropAspect = ratio;
    if (ratio != null) {
      // Largest rect with this ratio that fits inside the stage.
      var w = 1.0;
      var h = (stage.width / ratio) / stage.height;
      if (h > 1) {
        h = 1;
        w = (stage.height * ratio) / stage.width;
      }
      crop = Rect.fromCenter(center: const Offset(0.5, 0.5), width: w, height: h);
    }
    notifyListeners();
  }

  void moveCrop(Offset delta) {
    var r = crop.shift(delta);
    final dx = r.left < 0 ? -r.left : (r.right > 1 ? 1 - r.right : 0.0);
    final dy = r.top < 0 ? -r.top : (r.bottom > 1 ? 1 - r.bottom : 0.0);
    crop = r.shift(Offset(dx, dy));
    notifyListeners();
  }

  /// Drag one handle to [p] (normalized). [h] is -1 / 0 / 1 for the
  /// left/none/right side and [v] the same for top/none/bottom.
  void dragCropHandle(int h, int v, Offset p, Size stage) {
    var l = crop.left, t = crop.top, r = crop.right, b = crop.bottom;
    final px = p.dx.clamp(0.0, 1.0).toDouble();
    final py = p.dy.clamp(0.0, 1.0).toDouble();

    if (h < 0) l = px.clamp(0.0, r - _minCrop).toDouble();
    if (h > 0) r = px.clamp(l + _minCrop, 1.0).toDouble();
    if (v < 0) t = py.clamp(0.0, b - _minCrop).toDouble();
    if (v > 0) b = py.clamp(t + _minCrop, 1.0).toDouble();

    final ratio = cropAspect;
    if (ratio != null && h != 0 && v != 0) {
      // Corner with a locked ratio: the opposite corner stays fixed.
      final ax = h < 0 ? crop.right : crop.left;
      final ay = v < 0 ? crop.bottom : crop.top;
      var w = (px - ax).abs();
      var hh = w * stage.width / ratio / stage.height;
      // Room available in the direction of the drag.
      final maxW = h < 0 ? ax : 1 - ax;
      final maxH = v < 0 ? ay : 1 - ay;
      if (hh > maxH) {
        hh = maxH;
        w = hh * stage.height * ratio / stage.width;
      }
      if (w > maxW) {
        w = maxW;
        hh = w * stage.width / ratio / stage.height;
      }
      if (w < _minCrop || hh < _minCrop) return;
      l = h < 0 ? ax - w : ax;
      r = h < 0 ? ax : ax + w;
      t = v < 0 ? ay - hh : ay;
      b = v < 0 ? ay : ay + hh;
    }
    crop = Rect.fromLTRB(l, t, r, b);
    notifyListeners();
  }

  void resetCrop() {
    crop = const Rect.fromLTWH(0, 0, 1, 1);
    cropAspect = null;
    notifyListeners();
  }

  // ═════════════════════════ RESETS ═════════════════════════

  void resetAdjustments() => change(() {
        brightness = contrast = saturation = hue = 0;
        temperature = tint = exposure = 0;
        gamma = 1;
        opacity = 1;
      });

  void resetTransform() => change(() {
        quarterTurns = 0;
        rotation = straighten = 0;
        flipH = flipV = false;
        fillFrame = false;
        lockScale = true;
        scaleX = scaleY = 1;
        skewX = skewY = 0;
        perspX = perspY = 0;
      });

  void resetAll() {
    brightness = contrast = saturation = hue = 0;
    temperature = tint = exposure = 0;
    gamma = 1;
    opacity = 1;
    quarterTurns = 0;
    rotation = straighten = 0;
    flipH = flipV = false;
    fillFrame = false;
    lockScale = true;
    scaleX = scaleY = 1;
    skewX = skewY = 0;
    perspX = perspY = 0;
    crop = const Rect.fromLTWH(0, 0, 1, 1);
    cropAspect = null;
    notifyListeners();
  }
}
