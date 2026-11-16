import 'package:flutter/material.dart';
import 'package:image_viewer_2/editor/edit_controller.dart';
import 'package:image_viewer_2/editor/panels/panel_widgets.dart';
import 'package:image_viewer_2/widgets/app_colors.dart';

class AdjustPanel extends StatelessWidget {
  final EditController controller;
  const AdjustPanel({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PanelTitle(
            'Adjustments',
            trailing: TextButton(
              onPressed: controller.resetAdjustments,
              child: const Text('Reset'),
            ),
          ),
          PSlider(
            label: 'Brightness',
            value: controller.brightness,
            min: -1,
            max: 1,
            resetTo: 0,
            format: pct,
            onChanged: (v) => controller.change(() => controller.brightness = v),
          ),
          PSlider(
            label: 'Contrast',
            value: controller.contrast,
            min: -1,
            max: 1,
            resetTo: 0,
            format: pct,
            onChanged: (v) => controller.change(() => controller.contrast = v),
          ),
          PSlider(
            label: 'Saturation',
            value: controller.saturation,
            min: -1,
            max: 1,
            resetTo: 0,
            format: pct,
            onChanged: (v) => controller.change(() => controller.saturation = v),
          ),
          PSlider(
            label: 'Hue',
            value: controller.hue,
            min: -180,
            max: 180,
            resetTo: 0,
            format: (v) => '${v.round()}°',
            onChanged: (v) => controller.change(() => controller.hue = v),
          ),
          PSlider(
            label: 'Temperature (cool ↔ warm)',
            value: controller.temperature,
            min: -1,
            max: 1,
            resetTo: 0,
            format: pct,
            onChanged: (v) => controller.change(() => controller.temperature = v),
          ),
          PSlider(
            label: 'Tint (green ↔ magenta)',
            value: controller.tint,
            min: -1,
            max: 1,
            resetTo: 0,
            format: pct,
            onChanged: (v) => controller.change(() => controller.tint = v),
          ),
          PSlider(
            label: 'Exposure',
            value: controller.exposure,
            min: -2,
            max: 2,
            resetTo: 0,
            format: (v) => '${v >= 0 ? '+' : ''}${v.toStringAsFixed(2)} EV',
            onChanged: (v) => controller.change(() => controller.exposure = v),
          ),
          PSlider(
            label: 'Gamma',
            value: controller.gamma,
            min: 0.5,
            max: 2.4,
            resetTo: 1,
            format: (v) => v.toStringAsFixed(2),
            onChanged: (v) => controller.change(() => controller.gamma = v),
          ),
          PSlider(
            label: 'Opacity',
            value: controller.opacity,
            min: 0,
            max: 1,
            resetTo: 1,
            format: pct,
            onChanged: (v) =>controller.change(() =>controller.opacity = v),
          ),
          const SizedBox(height: 4),
          Text(
            'Tip: double-tap a label to reset that slider.',
            style: TextStyle(color: context.fgDim, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
