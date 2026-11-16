import 'package:flutter/material.dart';
import 'package:image_viewer_2/widgets/app_colors.dart';

const kSwatches = <Color>[
  Colors.white,
  Color(0xFF111111),
  Color(0xFFE53935),
  Color(0xFFFB8C00),
  Color(0xFFFDD835),
  Color(0xFF43A047),
  Color(0xFF00ACC1),
  Color(0xFF1E88E5),
  Color(0xFF8E24AA),
  Color(0xFFEC407A),
  Color(0xFF8D6E63),
  Color(0xFF9E9E9E),
];

String pct(double v) => '${(v * 100).round()}';
String degrees(double v) => '${v.toStringAsFixed(1)}°';

/// Wraps radians into -180..180 degrees for sliders.
double radToDeg(double rad) {
  final d = rad * 180 / 3.141592653589793;
  return ((d + 180) % 360 + 360) % 360 - 180;
}

double degToRad(double deg) => deg * 3.141592653589793 / 180;

/// Label + value + reset button + slider. Double-tap the label to reset.
class PSlider extends StatelessWidget {
  final String label;
  final double value, min, max;
  final double? resetTo;
  final int? divisions;
  final String Function(double)? format;
  final ValueChanged<double> onChanged;

  const PSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.resetTo,
    this.divisions,
    this.format,
  });

  @override
  Widget build(BuildContext context) {
    final changed = resetTo != null && (value - resetTo!).abs() > 1e-6;
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onDoubleTap: resetTo == null ? null : () => onChanged(resetTo!),
                  child: Text(label,
                      style: TextStyle(
                          color: context.fgMuted, fontSize: 13)),
                ),
              ),
              Text(
                format?.call(value) ?? value.toStringAsFixed(2),
                style: TextStyle(
                  color: changed ? primary : context.fgDim,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (resetTo != null)
                SizedBox(
                  width: 26,
                  height: 26,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    iconSize: 15,
                    tooltip: 'Reset',
                    onPressed: changed ? () => onChanged(resetTo!) : null,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape:
                  const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape:
                  const RoundSliderOverlayShape(overlayRadius: 14),
            ),
            child: Slider(
              value: value.clamp(min, max).toDouble(),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class PanelTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const PanelTitle(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: context.fg,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      );
}

class SubTitle extends StatelessWidget {
  final String text;
  const SubTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 6),
        child: Text(
          text.toUpperCase(),
          style: TextStyle(
            color: context.fgDim,
            fontSize: 11,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}

class SwatchRow extends StatelessWidget {
  final Color selected;
  final ValueChanged<Color> onPick;
  const SwatchRow({super.key, required this.selected, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final c in kSwatches)
          GestureDetector(
            onTap: () => onPick(c),
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: c,
                shape: BoxShape.circle,
                border: Border.all(
                  color: c == selected
                      ? const Color(0xFF7C9CFF)
                      : context.fg.withValues(alpha: 0.25),
                  width: c == selected ? 2.5 : 1,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class SwitchRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const SwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => SwitchListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        title: Text(label,
            style: TextStyle(color: context.fgMuted, fontSize: 13)),
        value: value,
        onChanged: onChanged,
      );
}
