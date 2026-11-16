import 'package:flutter/material.dart';
import 'package:image_viewer_2/settings/app_settings.dart';

// Scales the whole app (layout, text, hit-testing) by one factor.
//
// The child is laid out as if the window were 1/scale as big, then drawn
// scale times larger. Puted it in MaterialApp.builder so every screen,
// dialog and tooltip is covered
class UiScale extends StatelessWidget {
  final Widget child;
  const UiScale({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appSettings,
      child: child,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final s = appSettings.effectiveScale(mq.devicePixelRatio);
        if ((s - 1).abs() < 0.001) return child!;

        final w = mq.size.width / s;
        final h = mq.size.height / s;
        return ClipRect(
          child: Transform.scale(
            scale: s,
            alignment: Alignment.topLeft,
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: w,
              maxWidth: w,
              minHeight: h,
              maxHeight: h,
              // Widgets that read MediaQuery.size see the scaled size.
              child: MediaQuery(
                data: mq.copyWith(size: Size(w, h)),
                child: child!,
              ),
            ),
          ),
        );
      },
    );
  }
}
