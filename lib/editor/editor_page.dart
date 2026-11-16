import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:image_viewer_2/editor/edit_controller.dart';
import 'package:image_viewer_2/editor/edit_models.dart';
import 'package:image_viewer_2/editor/editor_stage.dart';
import 'package:image_viewer_2/editor/panels/adjust_panel.dart';
import 'package:image_viewer_2/editor/panels/crop_panel.dart';
import 'package:image_viewer_2/editor/panels/transform_panel.dart';
import 'package:image_viewer_2/widgets/app_colors.dart';

import 'package:flutter/rendering.dart';


// photo editor screen , Pops with the path of the last saved file (or null)
class EditorPage extends StatefulWidget {
  final String imagePath;
  const EditorPage({super.key, required this.imagePath});

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  // very large photo are decoded at most this big to
  // keep editing smooth
  static const int maxEditSide = 4096;
  // uper limit for the exported image's longest side
  static const double maxExportSide = 8192;

  final editController = EditController();
  final viewer = TransformationController();
  final boundaryKey = GlobalKey();

  ui.Image? _image;
  String? error;
  EditTool tool = EditTool.adjust;
  bool exporting = false;
  String? lastSaved;

  Size _area = Size.zero; // viewport of the image area
  Size _stage = Size.zero; // on-screen composition size
  Size _base = Size.zero; // image size after 90Deg turns

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    editController.dispose();
    viewer.dispose();
    _image?.dispose();
    super.dispose();
  }

  // Loading
  Future<void> _load() async {
    try {
      final bytes = await File(widget.imagePath).readAsBytes();
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      final desc = await ui.ImageDescriptor.encoded(buffer);

      int? tw, th;
      final longest = math.max(desc.width, desc.height);
      if (longest > maxEditSide) {
        final k = maxEditSide / longest;
        tw = (desc.width * k).round();
        th = (desc.height * k).round();
      }
      final codec = await desc.instantiateCodec(targetWidth: tw, targetHeight: th);
      final frame = await codec.getNextFrame();
      codec.dispose();
      desc.dispose();
      buffer.dispose();

      if (!mounted) {
        frame.image.dispose();
        return;
      }
      setState(() => _image = frame.image);
    } catch (e) {
      if (mounted) setState(() => error = 'Could not open this image.\n$e');
    }
  }

  // zoom
  void _zoomBy(double factor) {
    final cur = viewer.value.getMaxScaleOnAxis();
    final target = (cur * factor).clamp(1.0, 8.0).toDouble();
    if (target <= 1.01) {
      viewer.value = Matrix4.identity();
      return;
    }
    final applied = target / cur;
    final cx = _area.width / 2, cy = _area.height / 2;
    final m = Matrix4.translationValues(cx, cy, 0) *
        Matrix4.diagonal3Values(applied, applied, 1) *
        Matrix4.translationValues(-cx, -cy, 0);
    viewer.value = m * viewer.value;
  }

  void _resetZoom() => viewer.value = Matrix4.identity();

  void _close() => Navigator.of(context).pop( lastSaved);

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  // Export
  Future<void> _save() async {
    if (_image == null || exporting) return;

    final name = '${p.basenameWithoutExtension(widget.imagePath)}_edited.png';
    var out = await FilePicker.platform.saveFile(
      dialogTitle: 'Save edited image',
      fileName: name,
      initialDirectory: p.dirname(widget.imagePath),
      type: FileType.custom,
      allowedExtensions: ['png'],
    );
    if (out == null) return;
    if (p.extension(out).toLowerCase() != '.png') out = '$out.png';

    // Hide selection outlines for one frame, then capture.
    setState(() => exporting = true);
    try {
      await WidgetsBinding.instance.endOfFrame;

      final boundary = boundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) throw 'Nothing to export yet.';

      // Output at the photo's own resolution (capped).
      final ratio = math
          .max(
            1.0,
            math.min(
              _base.width / _stage.width,
              maxExportSide / math.max(_stage.width, _stage.height),
            ),
          )
          .toDouble();

      final full = await boundary.toImage(pixelRatio: ratio);
      final img = editController.hasCrop ? await _cropImage(full, editController.crop) : full;
      if (!identical(img, full)) full.dispose();
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      img.dispose();
      if (data == null) throw 'not encode the image';

      await File(out).writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
       lastSaved = out;
       _snack('Saved to $out');
    } catch (e) {
       _snack('Save failed: $e');
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }

  // cuts the crop rectangle (normalized) out of the exported image.
  Future<ui.Image> _cropImage(ui.Image src, Rect crop) async {
    final l = (crop.left * src.width).round();
    final t = (crop.top * src.height).round();
    final r = (crop.right * src.width).round().clamp(l + 1, src.width);
    final b = (crop.bottom * src.height).round().clamp(t + 1, src.height);
    final w = r-l, h=b-t;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawImageRect(
      src,
      Rect.fromLTWH(l.toDouble(), t.toDouble(), w.toDouble(), h.toDouble()),
      Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      Paint()..filterQuality = FilterQuality.high,
    );
    final picture = recorder.endRecording();
    final out = await picture.toImage(w, h);
    picture.dispose();
    return out;
  }

  // user Interface
  Widget _topBar() {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: context.barBg,
        border: Border(bottom: BorderSide(color: context.line)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: _close,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          Expanded(
            child: Text(
              p.basename(widget.imagePath),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: context.fgMuted),
            ),
          ),
          IconButton(
            tooltip: 'Zoom out',
            onPressed: () => _zoomBy(0.8),
            icon: const Icon(Icons.zoom_out_rounded),
          ),
          IconButton(
            tooltip: 'Zoom in',
            onPressed: () => _zoomBy(1.25),
            icon: const Icon(Icons.zoom_in_rounded),
          ),
          IconButton(
            tooltip: 'Fit to window',
            onPressed: _resetZoom,
            icon: const Icon(Icons.fit_screen_rounded),
          ),
          IconButton(
            tooltip: 'Reset all edits',
            onPressed: editController.resetAll,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
          const SizedBox(width: 4),
          FilledButton.icon(
            onPressed: _image == null || exporting ? null : _save,
            icon: exporting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_alt_rounded, size: 18),
            label: const Text('Save PNG'),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _stageArea() {
    return ListenableBuilder(
      listenable: editController,
      builder: (context, _) => LayoutBuilder(
        builder: (context, cons) {
          _area = Size(cons.maxWidth, cons.maxHeight);
          final img = _image;
          if (img == null) {
            return Center(
              child: error == null
                  ? const CircularProgressIndicator()
                  : Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: context.fgMuted)),
                    ),
            );
          }

          final iw = img.width.toDouble(), ih = img.height.toDouble();
          _base = editController.quarterTurns.isOdd ? Size(ih, iw) : Size(iw, ih);
          final avail = Size(
            math.max(40, cons.maxWidth - 48),
            math.max(40, cons.maxHeight - 48),
          );
          _stage = applyBoxFit(BoxFit.contain, _base, avail).destination;

          final cropping = tool == EditTool.crop && !exporting;
          return InteractiveViewer(
            transformationController: viewer,
            minScale: 1,
            maxScale: 8,
            panEnabled: !cropping,
            scaleEnabled: !cropping,
            child: Center(
              child: EditorStage(
                image: img,
                controller: editController,
                size: _stage,
                boundaryKey: boundaryKey,
                cropping: cropping,
                exporting: exporting,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _toolBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: Row(
        children: [
          for (final t in EditTool.values)
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => setState(() => tool = t),
              child: Container(
                width: 68,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: t == tool
                          ? Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.22)
                          : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(t.icon,
                        size: 22,
                        color: t == tool
                             ? Theme.of(context).colorScheme.primary
                             : context.fgMuted),
                    const SizedBox(height: 3),
                    Text(
                      t.label,
                      style: TextStyle(
                        fontSize: 11,
                        color: t == tool ? context.fg : context.fgDim,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _panelBody() {
    return switch (tool) {
      EditTool.adjust => AdjustPanel(controller: editController),
      EditTool.transform => TransformPanel(controller: editController),
      EditTool.crop => CropPanel(controller: editController, stage: () => _stage),
    };
  }

  Widget _sidePanel() {
    return Material(
      color: context.panelBg,
      child: Column(
        children: [
          _toolBar(),
          Divider(height: 1, color: context.line),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              // key: switching tabs gives each panel fresh state
              child: KeyedSubtree(key: ValueKey(tool), child: _panelBody()),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        body: Column(
          children: [
            _topBar(),
            Expanded(
              child: LayoutBuilder(
                builder: (context, cons){
                  if (cons.maxWidth >= 760){
                    return Row(
                      children: [
                        Expanded(child: _stageArea()),
                        VerticalDivider(width: 1, color: context.line),
                        SizedBox(width: 340, child: _sidePanel()),
                      ],
                    );
                  }
                  // when you resize the window too much 
                  // this will go like phone layout 
                  // just like a single swipe column
                  return Column(
                    children: [
                      Expanded(child: _stageArea()),
                      Divider(height: 1, color: context.line),
                      SizedBox(
                        height: math.min(300, cons.maxHeight * 0.5),
                        child: _sidePanel(),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
