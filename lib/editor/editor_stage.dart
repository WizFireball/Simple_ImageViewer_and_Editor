import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:image_viewer_2/editor/edit_controller.dart';
import 'package:image_viewer_2/editor/painters.dart';
import 'package:image_viewer_2/widgets/app_colors.dart';

// Steps in order thing work : photo (ColorFiltered + Matrix4) → text layers
// Matrix4 means tranfromation if you forgot what it means

// Everything inside the RepaintBoundary is what gets exported or in simple
// terms everthing inside crop get exported

class EditorStage extends StatefulWidget {
  final ui.Image image;
  final EditController controller;
  final Size size; // on-screen size of the composition
  final GlobalKey boundaryKey;
  final bool cropping; // crop tool active: show handles, capture pointer
  final bool exporting;

  const EditorStage({
    super.key,
    required this.image,
    required this.controller,
    required this.size,
    required this.boundaryKey,
    required this.cropping,
    required this.exporting,
  });

  @override
  State<EditorStage> createState() => _EditorStageState();
}

class _EditorStageState extends State<EditorStage> {
  // Total scale between the stage and the screen: InteractiveViewer zoom
  // times the app-wide UI scale. Read from the render tree so it is always
  // right, whatever is above this widget.
  double _screenScale() {
    final box = context.findRenderObject();
    if (box is RenderBox && box.hasSize) {
      return box.getTransformTo(null).getMaxScaleOnAxis();
    }
    return 1;
  }

  Offset _norm(Offset p) =>
      Offset(p.dx / widget.size.width, p.dy / widget.size.height);

  // photo
  Widget _buildPhoto(EditController c, Size s) {
    // with 90° / 270° turns the photo box is landscape↔portrait swapped;
    // the rotation in photoMatrix() then brings it back to the stage.
    final box = c.quarterTurns.isOdd ? Size(s.height, s.width) : s;
    final gamma = c.gammaBlend;

    Widget photo = SizedBox.expand(
      child: CustomPaint(
        painter: PhotoPainter(
          image: widget.image,
          gammaMode: gamma?.mode,
          gammaAlpha: gamma?.alpha ?? 0,
        ),
      ),
    );
    if (c.hasColorChanges) {
      photo = ColorFiltered(colorFilter: c.colorFilter, child: photo);
    }

    return Positioned.fill(
      child: Transform(
        alignment: Alignment.center,
        transform: c.photoMatrix(s),
        child: OverflowBox(
          minWidth: box.width,
          maxWidth: box.width,
          minHeight: box.height,
          maxHeight: box.height,
          child: photo,
        ),
      ),
    );
  }

  // ── Crop overlay ────────────────────────────────────────────
  // Which handle is being dragged: h/v are -1, 0 or 1; "move" = whole box.
  int _hh = 0, _hv = 0;
  bool _move = false;
  bool _hit = false;

  void _cropDown(Offset local) {
    final c = widget.controller;
    final s = widget.size;
    final z = _screenScale();
    final tol = 16 / z; // 16 screen pixels, whatever the zoom
    final r = Rect.fromLTRB(
      c.crop.left * s.width,
      c.crop.top * s.height,
      c.crop.right * s.width,
      c.crop.bottom * s.height,
    );

    int side(double v, double lo, double hi) {
      if ((v - lo).abs() <= tol) return -1;
      if ((v - hi).abs() <= tol) return 1;
      return 0;
    }

    final inY = local.dy >= r.top - tol && local.dy <= r.bottom + tol;
    final inX = local.dx >= r.left - tol && local.dx <= r.right + tol;
    var h = inY ? side(local.dx, r.left, r.right) : 0;
    var v = inX ? side(local.dy, r.top, r.bottom) : 0;

    // With a locked ratio only corners resize.
    if (c.cropAspect != null && (h == 0 || v == 0)) {
      h = 0;
      v = 0;
    }

    _hh = h;
    _hv = v;
    _move = h == 0 && v == 0 && r.contains(local);
    _hit = _move || h != 0 || v != 0;
  }

  Widget _buildCropOverlay(EditController c) {
    final s = widget.size;
    return Positioned.fill(
      child: MouseRegion(
        cursor: SystemMouseCursors.precise,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanDown: (d) => _cropDown(d.localPosition),
          onPanUpdate: (d) {
            if (!_hit) return;
            if (_move) {
              c.moveCrop(Offset(d.delta.dx / s.width, d.delta.dy / s.height));
            } else {
              c.dragCropHandle(_hh, _hv, _norm(d.localPosition), s);
            }
          },
          onPanEnd: (_) => _hit = false,
          onPanCancel: () => _hit = false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final s = widget.size;

    return SizedBox(
      width: s.width,
      height: s.height,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: CheckerPainter(dark: context.isDark)),
          ),

          // Everything inside this boundary is exported.
          RepaintBoundary(
            key: widget.boundaryKey,
            child: SizedBox(
              width: s.width,
              height: s.height,
              child: ClipRect(
                child: Stack(
                  children: [
                    _buildPhoto(c, s),
                  ],
                ),
              ),
            ),
          ),

          // Dim outside the crop box (always when a crop exists, with
          // handles only while the Crop tab is open).
          if (!widget.exporting && (c.hasCrop || widget.cropping))
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: CropPainter(
                    crop: c.crop,
                    showHandles: widget.cropping,
                    handle: 14 / _screenScale(),
                  ),
                ),
              ),
            ),

          if (widget.cropping && !widget.exporting) _buildCropOverlay(c),
        ],
      ),
    );
  }
}
