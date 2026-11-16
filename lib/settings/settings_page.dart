import 'package:flutter/material.dart';
import 'package:image_viewer_2/settings/app_settings.dart';
// import 'package:image_viewer_2/widgets/app_colors.dart';
import 'package:image_viewer_2/widgets/control_pill.dart';
import 'package:image_viewer_2/widgets/nav_arrow_button.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.transparent,
        actions: [
          TextButton.icon(
            onPressed: appSettings.reset,
            icon: const Icon(Icons.restart_alt_rounded),
            label: const Text('Reset to defaults'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: ListenableBuilder(
            listenable: appSettings,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              children: [
                _preview(context),
                const SizedBox(height: 20),
                _themeSection(context),
                const SizedBox(height: 20),
                _scaleSection(context),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _toolbarColumn(context)),
                    const SizedBox(width: 32),
                    Expanded(child: _otherColumn(context)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Left column: toolbar ──
  Widget _toolbarColumn(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _section(context, 'Toolbar'),
        _SizeSlider(
          label: 'Text size',
          value: appSettings.pillTextSize,
          min: 10,
          max: 28,
          onChanged: (v) => appSettings.pillTextSize = v,
        ),
        _SizeSlider(
          label: 'Icon size',
          value: appSettings.pillIconSize,
          min: 16,
          max: 48,
          onChanged: (v) => appSettings.pillIconSize = v,
        ),
        _SizeSlider(
          label: 'Opacity',
          value: appSettings.pillOpacity,
          min: 0,
          max: 1,
          divisions: 100,
          display: (v) => '${(v * 100).round()}%',
          onChanged: (v) => appSettings.pillOpacity = v,
        ),
        _BlurSwitch(
          value: appSettings.pillBlur,
          opacity: appSettings.pillOpacity,
          onChanged: (v) => appSettings.pillBlur = v,
        ),
      ],
    );
  }

  // === Right column: arrows, tooltips, info panel ===
  Widget _otherColumn(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _section(context, 'Arrow buttons'),
        _SizeSlider(
          label: 'Arrow icon size',
          value: appSettings.arrowIconSize,
          min: 16,
          max: 64,
          onChanged: (v) => appSettings.arrowIconSize = v,
        ),
        const SizedBox(height: 16),
        _section(context, 'Tooltips'),
        _SizeSlider(
          label: 'Tooltip text size',
          value: appSettings.tooltipTextSize,
          min: 10,
          max: 24,
          onChanged: (v) => appSettings.tooltipTextSize = v,
        ),
        const SizedBox(height: 16),
        _section(context, 'Details panel'),
        _SizeSlider(
          label: 'Opacity',
          value: appSettings.infoOpacity,
          min: 0,
          max: 1,
          divisions: 100,
          display: (v) => '${(v * 100).round()}%',
          onChanged: (v) => appSettings.infoOpacity = v,
        ),
        _BlurSwitch(
          value: appSettings.infoBlur,
          opacity: appSettings.infoOpacity,
          onChanged: (v) => appSettings.infoBlur = v,
        ),
      ],
    );
  }

  // ── Appearance: light / dark / follow the system ──
  Widget _themeSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _section(context, 'Appearance'),
        const SizedBox(height: 6),
        SegmentedButton<ThemeMode>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(
              value: ThemeMode.system,
              icon: Icon(Icons.brightness_auto_rounded),
              label: Text('System'),
            ),
            ButtonSegment(
              value: ThemeMode.light,
              icon: Icon(Icons.light_mode_rounded),
              label: Text('Light'),
            ),
            ButtonSegment(
              value: ThemeMode.dark,
              icon: Icon(Icons.dark_mode_rounded),
              label: Text('Dark'),
            ),
          ],
          selected: {appSettings.themeMode},
          onSelectionChanged: (s) {
            appSettings.themeMode = s.first;
            appSettings.save();
          },
        ),
      ],
    );
  }

  // ── Interface scale: automatic OR manual, never both ──
  Widget _scaleSection(BuildContext context) {
    final dpr = MediaQuery.of(context).devicePixelRatio;
    final applied = appSettings.effectiveScale(dpr);
    final auto = appSettings.autoScale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _section(context, 'Interface scale'),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: const Text('Automatic scaling'),
          subtitle: Text(
            auto
                ? 'Windows display scale: ${(dpr * 100).round()}%  →  '
                    'UI scale: ${(applied * 100).round()}%. '
                    'Turn off to set it yourself.'
                : 'Off. Using the manual slider below.',
          ),
          value: auto,
          onChanged: (v) {
            appSettings.autoScale = v;
            appSettings.save();
          },
        ),
        _ScaleSlider(enabled: !auto),
      ],
    );
  }

  Widget _section(BuildContext context, String title) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      );

  // Preview sits on the OPPOSITE brightness of the current theme on
  // purpose, so you can check readability in the worst case.
  Widget _preview(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        // gradient: LinearGradient(
        //   colors: context.isDark
        //       ? const [Color(0xFFF4F4F4), Color(0xFFCFE3FF)]
        //       : const [Color(0xFF2B2B2B), Color(0xFF1B2A44)],
        //   begin: Alignment.topLeft,
        //   end: Alignment.bottomRight,
        // ),
        image: DecorationImage(
          image: AssetImage("assets/strip.png"),
          fit: .cover
        )
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: ControlPill(
              label: '3 / 24',
              fileName: 'holiday_photo.jpg',
              isFullScreen: false,
              isInfoOpen: false,
              onOpen: () {},
              onZoomOut: () {},
              onZoomIn: () {},
              onRotate: () {},
              onEdit: () {},
              onFullscreen: () {},
              onInfo: () {},
              onSettings: () {},
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              NavArrowButton(
                  onPressed: () {}, icon: Icons.chevron_left_rounded),
              const SizedBox(width: 12),
              NavArrowButton(
                  onPressed: () {}, icon: Icons.chevron_right_rounded),
              const SizedBox(width: 32),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Tooltip sample',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: appSettings.tooltipTextSize,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Manual UI scale. The new scale is applied only when you let go of the
/// slider: rescaling the whole UI while dragging would move the slider
/// under your cursor.
class _ScaleSlider extends StatefulWidget {
  final bool enabled;
  const _ScaleSlider({required this.enabled});

  @override
  State<_ScaleSlider> createState() => _ScaleSliderState();
}

class _ScaleSliderState extends State<_ScaleSlider> {
  double? _drag;

  @override
  Widget build(BuildContext context) {
    final v = (_drag ?? appSettings.manualScale).clamp(0.6, 2.0).toDouble();
    return Opacity(
      opacity: widget.enabled ? 1 : 0.4,
      child: Row(
        children: [
          const SizedBox(width: 120, child: Text('Manual scale')),
          Expanded(
            child: Slider(
              value: v,
              min: 0.6,
              max: 2.0,
              divisions: 28,
              onChanged: widget.enabled ? (x) => setState(() => _drag = x) : null,
              onChangeEnd: (x) {
                appSettings.manualScale = x;
                appSettings.save();
                setState(() => _drag = null);
              },
            ),
          ),
          SizedBox(
            width: 48,
            child: Text('${(v * 100).round()}%', textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}

class _BlurSwitch extends StatelessWidget {
  final bool value;
  final double opacity;
  final ValueChanged<bool> onChanged;

  const _BlurSwitch({
    required this.value,
    required this.opacity,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final inactive = opacity <= 0 || opacity >= 1;
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: const Text('Frosted glass blur'),
      subtitle: Text(
        inactive
            ? 'No effect at ${(opacity * 100).round()}% opacity. '
                'Set opacity between 1% and 99% to see it.'
            : 'Blurs the image behind it. Uses more GPU.',
      ),
      value: value,
      onChanged: (v) {
        onChanged(v);
        appSettings.save();
      },
    );
  }
}

class _SizeSlider extends StatelessWidget {
  final String label;
  final double value, min, max;
  final ValueChanged<double> onChanged;
  final int? divisions;
  final String Function(double)? display;

  const _SizeSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
    this.display,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 120, child: Text(label)),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions ?? (max - min).round(),
            onChanged: onChanged,
            onChangeEnd: (_) => appSettings.save(),
          ),
        ),
        SizedBox(
          width: 48,
          child: Text(
            display?.call(value) ?? '${value.round()} px',
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
