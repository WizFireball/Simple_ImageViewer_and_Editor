# Simple Image Viewer

A fast, minimal desktop image viewer built with Flutter. Pick one photo and browse everything in its folder, zoom in on details, check file info, and make quick non-destructive edits, all from a clean, auto-hiding UI.

## Download the program 
From releases an exe is provided there
[Download latest release](https://github.com/WizFireball/Simple_ImageViewer_and_Editor/releases/latest)


## Screenshots

### Start screen

![Start screen](screenshots/empty-state.png)

### Viewer with floating controls

![Viewer with floating controls](screenshots/viewer.png)

### Zoomed in (high-res decode)

![Zoomed in](screenshots/zoom.png)

### Details panel

![Details panel](screenshots/details-panel.png)

### Editor: Adjust

![Editor: Adjust](screenshots/editor-adjust.png)

### Editor: Transform

![Editor: Transform](screenshots/editor-transform.png)

### Editor: Crop

![Editor: Crop](screenshots/editor-crop.png)

### Settings

![Settings](screenshots/settings.png)

## Features

**Viewing**
- Open any image and browse every image in the same folder (JPG, JPEG, PNG, GIF, BMP, WebP), sorted by filename
- Keyboard and on-screen navigation arrows, with an `n / total` counter
- Smooth zoom (1x to 6x) with scroll/pinch, `+` / `-` keys, or double-click to zoom toward the cursor
- 90° rotation, fullscreen mode
- Floating control pill and arrows that fade out after 2 seconds of inactivity (and stay put while hovered)

**Details panel**
- File name, folder, real format (detected from file header, so a `.jpg` that is really a PNG is reported correctly), dimensions, file size, created and modified dates

**Built-in editor**
- **Adjust:** brightness, contrast, saturation, hue, temperature, tint, exposure, gamma, opacity
- **Transform:** 90° rotate, flip horizontal/vertical, free angle, straighten, fill-frame, scale (lockable aspect ratio), skew, perspective tilt
- **Crop:** free crop or presets (1:1, 4:3, 3:4, 3:2, 2:3, 16:9, 9:16)
- Non-destructive: the original file is never touched. Edits are previewed live and only baked into pixels when you save a copy as `<name>_edited.png`
- Saved copies appear in the viewer's folder list automatically

**Settings**
- Theme: System / Light / Dark (dark by default)
- Control pill text/icon size and opacity, optional frosted-glass blur
- Info panel opacity and blur, arrow and tooltip sizes
- Automatic UI scaling based on display DPI, or a manual scale slider
- Everything persists between launches

**Memory-conscious by design**
- Images are decoded at roughly screen resolution, and re-decoded at higher resolution (up to 4096px) only while zoomed in
- Image cache capped at 5 images / 80 MB
- No cross-fade between images, so two full images are never held at once

## Keyboard Shortcuts

| Key                 | Action                 |
| ------------------- | ---------------------- |
| `←` / `→`           | Previous / next image  |
| `+` / `-`           | Zoom in / out          |
| `0`                 | Reset zoom             |
| `Ctrl` + `R`        | Rotate 90°             |
| `F`                 | Toggle fullscreen      |
| `I`                 | Toggle details panel   |
| `E`                 | Open editor            |
| `Esc`               | Close details panel    |
| `Ctrl` + `,`        | Open settings          |



## Project Structure

```
lib/
├── main.dart              # App entry, window setup, theme, image cache limits
├── image_viewer.dart      # Main viewer: navigation, zoom, shortcuts, auto-hiding controls
├── editor/
│   ├── editor_page.dart       # Editor screen and PNG export
│   ├── editor_stage.dart      # Live preview canvas
│   ├── edit_controller.dart   # Edit state, color matrix, geometry transforms
│   ├── edit_models.dart       # Editor tool tabs
│   ├── painters.dart          # Custom painters (crop overlay etc.)
│   └── panels/                # Adjust, Transform, and Crop side panels
├── models/
│   └── image_details.dart # Reads size/format/dates without a full decode
├── settings/
│   ├── app_settings.dart  # Settings state + persistence
│   └── settings_page.dart # Settings UI
└── widgets/               # Control pill, info panel, nav arrows, glass surface, colors, UI scale
```

## How the Editor Works

All edits live in `EditController` and never modify the source file:

- **Color:** every adjustment is expressed as a 5x5 color matrix; they are multiplied into one matrix so a single `ColorFilter` does all the work
- **Geometry:** rotation, flip, scale, skew, and perspective are combined into a single `Matrix4`
- **Export:** only when you press **Save PNG** is the composition rendered to pixels and written to disk

## Known Limitations 

- State management uses `setState`
- Image cache policy (decoded vs. encoded) is still being tuned
- Zoom transitions between preview and high-res decode have minor rough edges
- Editor exports PNG only
