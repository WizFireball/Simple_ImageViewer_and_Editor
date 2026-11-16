import 'package:flutter/material.dart';

// Tabs of the editor side panel
enum EditTool{ 
  adjust,
  transform, 
  crop 
}

extension EditToolX on EditTool{
  String get label => switch (this) {
        EditTool.adjust => 'Adjust',
        EditTool.transform => 'Transform',
        EditTool.crop => 'Crop',
      };

  IconData get icon => switch (this){
        EditTool.adjust => Icons.tune_rounded,
        EditTool.transform => Icons.rotate_90_degrees_ccw_rounded,
        EditTool.crop => Icons.crop_rounded,
      };
}
