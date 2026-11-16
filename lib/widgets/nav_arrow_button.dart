import 'package:flutter/material.dart';
import 'package:image_viewer_2/settings/app_settings.dart';
import 'package:image_viewer_2/widgets/app_colors.dart';

class NavArrowButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;

  const NavArrowButton({
    super.key,
    required this.onPressed,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appSettings,
      builder: (context, _) => IconButton.filled(
        onPressed: onPressed,
        icon: Icon(icon),
        iconSize: appSettings.arrowIconSize,
        style: IconButton.styleFrom(
          fixedSize: Size.square(appSettings.arrowButtonSize),
          backgroundColor: context.glass.withValues(alpha: 0.75),
          foregroundColor: context.fg,
          side: BorderSide(color: context.fg.withValues(alpha: 0.14)),
          hoverColor: context.fg.withValues(alpha: 0.12),
        ),
      ),
    );
  }
}
