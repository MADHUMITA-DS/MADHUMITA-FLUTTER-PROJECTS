import 'dart:io';
import 'package:flutter/material.dart';
import '../widgets/filter_panel.dart';
import '../widgets/doodle_canvas.dart';
import '../widgets/text_sticker.dart';
import '../widgets/toolbars.dart';
import 'preview_screen.dart';

class EditorScreen extends StatefulWidget {
  final String imagePath;
  const EditorScreen({required this.imagePath, super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  double _brightness = 1.0;
  double _contrast = 1.0;
  double _saturation = 1.0;
  String _mode = 'none'; // 'brush', 'text', 'image', 'layers', etc.

  void _activateBrush() {
  showModalBottomSheet(
    context: context,
    builder: (context) => const DoodleCanvas(), // Put doodle tool controls here
  );
}

void _activateText() {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("Text Tool"),
      content: const TextField(decoration: InputDecoration(hintText: "Enter Text")),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("OK"),
        ),
      ],
    ),
  );
}

void _activateImage() {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("Image Tool"),
      content: const Text("Add stickers or frames here."),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("OK"),
        ),
      ],
    ),
  );
}

void _activateLayers() {
  showModalBottomSheet(
    context: context,
    builder: (context) => Container(
      height: 200,
      child: Column(
        children: const [
          ListTile(title: Text('Background Layer')),
          ListTile(title: Text('Doodle Layer')),
          ListTile(title: Text('Text Layer')),
        ],
      ),
    ),
  );
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Toolbars.topEditorBar(context, onExport: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PreviewScreen(imagePath: widget.imagePath),
          ),
        );
      }),
      body: Stack(
        children: [
          Positioned.fill(
            child: ColorFiltered(
              colorFilter: ColorFilter.matrix(_calculateColorMatrix()),
              child: Image.file(
                File(widget.imagePath),
                fit: BoxFit.contain,
              ),
            ),
          ),
          // Only show DoodleCanvas if brush mode is active
          if (_mode == 'brush') const DoodleCanvas(),
          // Only show TextSticker if text mode is active
          if (_mode == 'text') const TextSticker(),
          // Extend this area: for example, show stickers panel if _mode == 'image'
          // Always show FilterPanel at the bottom for filter controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: FilterPanel(
              brightness: _brightness,
              contrast: _contrast,
              saturation: _saturation,
              onBrightnessChanged: (v) => setState(() => _brightness = v),
              onContrastChanged: (v) => setState(() => _contrast = v),
              onSaturationChanged: (v) => setState(() => _saturation = v),
              onEdit: () {
                // Future: bring up custom filter editor, e.g. more advanced controls
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Toolbars.bottomEditorBar(
        onBrush: _activateBrush,
        onText: _activateText,
        onImage: _activateImage,
        onLayers: _activateLayers,
      ),
    );
  }

  List<double> _calculateColorMatrix() {
    // Basic color filter example: in production use a color filter library for better accuracy
    final b = _brightness;
    final c = _contrast;
    final s = _saturation;

    return [
      c * s, 0, 0, 0, 0, //
      0, c * s, 0, 0, 0, //
      0, 0, c * s, 0, 0, //
      0, 0, 0, 1, 0, //
    ];
  }
}
