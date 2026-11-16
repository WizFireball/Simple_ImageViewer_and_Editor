import 'package:flutter/material.dart';
import 'package:image_viewer_2/editor/edit_controller.dart';
import 'package:image_viewer_2/editor/panels/panel_widgets.dart';
import 'package:image_viewer_2/widgets/app_colors.dart';

// Aspect ratio presets: label → width / height (null = free)
const _ratios = <(String, double?)>[
  ('Free', null),
  ('1:1', 1),
  ('4:3', 4 / 3),
  ('3:4', 3 / 4),
  ('3:2', 3 / 2),
  ('2:3', 2 / 3),
  ('16:9', 16 / 9),
  ('9:16', 9 / 16),
];

class CropPanel extends StatelessWidget {
  final EditController controller;

  /// Current on-screen size of the composition (needed to fit a ratio).
  final Size Function() stage;
  const CropPanel({super.key, required this.controller , required this.stage});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PanelTitle(
            'Crop',
            trailing: TextButton(
              onPressed: controller.hasCrop || controller.cropAspect != null ? controller.resetCrop : null,
              child: const Text('Reset'),
            ),
          ),
          const SubTitle('Aspect ratio'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, ratio) in _ratios)
                ChoiceChip(
                  label: Text(label),
                  selected: controller.cropAspect == ratio,
                  onSelected: (_) => controller.setCropAspect(ratio, stage()),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Drag the corners or edges of the box on the image to choose '
            'the area to keep. Drag inside the box to move it.\n\n'
            'With a fixed ratio only the corners resize.\n\n'
            'The crop is applied when you press Save.',
            style: TextStyle(color: context.fgDim, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
