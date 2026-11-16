import 'package:flutter/material.dart';
import 'package:image_viewer_2/models/image_details.dart';
import 'package:image_viewer_2/settings/app_settings.dart';
import 'package:image_viewer_2/widgets/app_colors.dart';
import 'package:image_viewer_2/widgets/glass_surface.dart';

/// Centered details card. Its opacity and frosted effect are controlled
/// by their own settings (infoOpacity / infoBlur), separate from the pill.
class InfoPanel extends StatelessWidget {
  final Future<ImageDetails> future;
  final VoidCallback onClose;

  const InfoPanel({super.key, required this.future, required this.onClose});

  String _date(DateTime t) =>
      '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}  '
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appSettings,
      builder: (context, _) => GlassSurface(
        opacity: appSettings.infoOpacity,
        blur: appSettings.infoBlur,
        radius: 20,
        padding: const EdgeInsets.fromLTRB(24, 12, 12, 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 320, maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Details',
                      style: TextStyle(
                        color: context.fg,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close (Esc)',
                    onPressed: onClose,
                    icon: Icon(Icons.close_rounded, color: context.fg),
                  ),
                ],
              ),
              FutureBuilder<ImageDetails>(
                future: future,
                builder: (context, snap) {
                  if (snap.hasError) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('Could not read this image',
                          style: TextStyle(color: context.fgMuted)),
                    );
                  }
                  if (!snap.hasData) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  }
                  final d = snap.data!;
                  return Column(
                    children: [
                      _row(context, 'Name', d.name),
                      _row(context, 'Format', d.format),
                      _row(context, 'Resolution', '${d.width} × ${d.height}'),
                      _row(context, 'Size', formatBytes(d.bytes)),
                      _row(context, 'Created', _date(d.created)),
                      _row(context, 'Modified', _date(d.modified)),
                      _row(context, 'Folder', d.folder),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 90,
              child: Text(label, style: TextStyle(color: context.fgMuted)),
            ),
            Expanded(
              child: Text(
                value,
                style: TextStyle(color: context.fg),
                softWrap: true,
              ),
            ),
          ],
        ),
      );
}
