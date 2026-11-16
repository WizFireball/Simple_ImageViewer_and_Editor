import 'package:flutter/material.dart';
import 'package:image_viewer_2/image_viewer.dart';
import 'package:image_viewer_2/settings/app_settings.dart';
import 'package:image_viewer_2/widgets/app_colors.dart';
import 'package:image_viewer_2/widgets/ui_scale.dart';
import 'package:window_manager/window_manager.dart';

// [Issue] :  Visual Bug in camvas in Bottom and right corner
//            will fix later [FIXED]
//
// [Improvment] : u can swap that logic file load into memory to check
//                its details into just reading some bytes not very big
//                improvement , will check later.
//
// [Improvement] : this is going to be pain in ass pick a statemanagment
//                 tool and swap this setstate(){} with bloc or riverpod.
//
// [Tip] : Remove tjis light theme or change its while color its so bright
//         to look at , will see may be not touch it
//         [DONE] Swapped it with a shade of Blue
//
//
// [ISSUE] : Memory problems since i not thinked about this in the start
//  there are issue for loading large image it will load the whole image
//  then decode it and show it to you on the screen which is not good.
//
//    [Detailed Description] : Assume you got 1080P monitor and loading
//    a larger Resolution Image assume 4k so current logic load the whole
//    4K image onto the RAM instead of just loading 1080P to reduce RAM 
//    usage and only load rest while zooming.
//    [SOLVED Partly with some zoom issues]
//    
//    [Another]
//    Transition effect from one image to another for 200ms this make
//    to have both images loaded at the same time for 200ms which
//    cause memory spikes.   
//    [SOLVED] : Set it to ZERO
//
//    [Cache Size]
//    i not defined Cache Size so flutter haddle it automatically
//    which make your recently watched images to stays in RAM and i am
//    not sure they stay in RAM in decored or encoded formart.
//    [Partly Fixed]
//
//    If its in decoded format then its another memory issue and i am
//    not sure its going to be a memeory issue of design choice.
//    If decoded -> more RAM consumption and near no more computation neded
//    If encded -> Less RAM Consumption but need to decode it again
//    [WILL COME TO THIS LATER]
//
//


// [ISSUE] : Little to no comments add comments brother i know if you open
// this project again to see or to fix somthing you can't understand shit
// in the edit_controller and matrix4 tranformation.
// Rest is easy to understand since mostly is UI
// [Partly Solved]


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();
  PaintingBinding.instance.imageCache
  ..maximumSize = 5
  ..maximumSizeBytes = 80 << 20; // 80 MB

  
  await appSettings.load();

  const windowOptions = WindowOptions(
    size: Size(960, 640),
    minimumSize: Size(480, 360),
    center: true,
    backgroundColor: darkBg,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.normal,
  );
  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  ThemeData _theme(Brightness b) {
    final dark = b == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: ColorScheme.fromSeed(
        // seedColor: const Color(0xFF7C9CFF),
        seedColor: const Color(0xFF5F83ED),
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
        brightness: b,
      ),
      scaffoldBackgroundColor: dark ? darkBg : lightBg,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild the MaterialApp only when the theme mode changes.
    return ListenableBuilder(
      listenable: appSettings,
      builder: (context, _) => MaterialApp(
        title: 'Image Viewer',
        debugShowCheckedModeBanner: false,
        themeMode: appSettings.themeMode,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        // Only the tooltips rebuild when the tooltip size changes,
        // not the whole app.
        builder: (context, child) => UiScale(
            child: ValueListenableBuilder<double>(
          valueListenable: appSettings.tooltipSize,
          child: child,
          builder: (context, size, child) => TooltipTheme(
            data: TooltipThemeData(
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(6),
              ),
              textStyle: TextStyle(color: Colors.white, fontSize: size),
              waitDuration: const Duration(milliseconds: 500),
            ),
            child: child!,
          ),
        )),
        home: const ImageViewer(),
      ),
    );
  }
}


