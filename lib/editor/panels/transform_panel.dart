import 'package:flutter/material.dart';
import 'package:image_viewer_2/editor/edit_controller.dart';
import 'package:image_viewer_2/editor/panels/panel_widgets.dart';
import 'package:image_viewer_2/widgets/app_colors.dart';

class TransformPanel extends StatelessWidget {
  final EditController controller;
  const TransformPanel({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PanelTitle(
            'Transform',
            trailing: TextButton(
              onPressed: controller.resetTransform,
              child: const Text('Reset'),
            ),
          ),

          // 90° steps + flips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => controller.rotate90(-1),
                icon: const Icon(Icons.rotate_left_rounded, size: 18),
                label: const Text('90° left'),
              ),


              OutlinedButton.icon(
                onPressed: () => controller.rotate90(1),
                icon: const Icon(Icons.rotate_right_rounded, size: 18),
                label: const Text('90° right'),
              ),


              FilterChip(
                avatar: const Icon(Icons.flip_rounded, size: 18),
                label: const Text('Flip left-right'),
                selected: controller.flipH,
                onSelected: (v) => controller.change(() => controller.flipH = v),
              ),


              FilterChip(
                avatar: const RotatedBox(
                  quarterTurns: 1,
                  child: Icon(Icons.flip_rounded, size: 18),
                ),
                label: const Text('Flip top-bottom'),
                selected: controller.flipV,
                onSelected: (v) => controller.change(() => controller.flipV = v),
              ),


            ],
          ),

          const SubTitle('Rotate'),
          PSlider(
            label: 'Free angle',
            value: controller.rotation,
            min: -180,
            max: 180,
            resetTo: 0,
            format: degrees,
            onChanged: (v) => controller.change(() => controller.rotation = v),
          ),


          PSlider(
            label: 'Straighten',
            value: controller.straighten,
            min: -15,
            max: 15,
            resetTo: 0,
            format: degrees,
            onChanged: (v) => controller.change(() => controller.straighten = v),
          ),


          SwitchRow(
            label: 'Fill frame (no empty corners)',
            value: controller.fillFrame,
            onChanged: (v) => controller.change(() => controller.fillFrame = v),
          ),

          const SubTitle('Resize / scale'),
          SwitchRow(
            label: 'Lock aspect ratio',
            value: controller.lockScale,
            onChanged: (v) => controller.change(() {
              controller.lockScale = v;
              if (v) controller.scaleY = controller.scaleX;
            }),
          ),


          if (controller.lockScale)
            PSlider(
              label: 'Scale',
              value: controller.scaleX,
              min: 0.25,
              max: 3,
              resetTo: 1,
              format: (v) => '${pct(v)}%',
              onChanged: (v) => controller.change(() {
                controller.scaleX = v;
                controller.scaleY = v;
              }),
            )


          else ...[
            PSlider(
              label: 'Width',
              value: controller.scaleX,
              min: 0.25,
              max: 3,
              resetTo: 1,
              format: (v) => '${pct(v)}%',
              onChanged: (v) => controller.change(() => controller.scaleX = v),
            ),


            PSlider(
              label: 'Height',
              value: controller.scaleY,
              min: 0.25,
              max: 3,
              resetTo: 1,
              format: (v) => '${pct(v)}%',
              onChanged: (v) => controller.change(() => controller.scaleY = v),
            ),
          ],

          const SubTitle('Skew'),
          PSlider(
            label: 'Skew horizontal',
            value: controller.skewX,
            min: -40,
            max: 40,
            resetTo: 0,
            format: degrees,
            onChanged: (v) => controller.change(() => controller.skewX = v),
          ),

          PSlider(
            label: 'Skew vertical',
            value: controller.skewY,
            min: -40,
            max: 40,
            resetTo: 0,
            format: degrees,
            onChanged: (v) => controller.change(() => controller.skewY = v),
          ),

          const SubTitle('Perspective'),
          PSlider(
            label: 'Tilt up / down',
            value: controller.perspX,
            min: -60,
            max: 60,
            resetTo: 0,
            format: degrees,
            onChanged: (v) => controller.change(() => controller.perspX = v),
          ),

          PSlider(
            label: 'Tilt left / right',
            value: controller.perspY,
            min: -60,
            max: 60,
            resetTo: 0,
            format: degrees,
            onChanged: (v) => controller.change(() => controller.perspY = v),
          ),
          
          const SizedBox(height: 4),
          Text(
            'Zoom & pan: mouse wheel / drag on the image, or the + − buttons '
            'in the top bar.',
            style: TextStyle(color: context.fgDim, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
