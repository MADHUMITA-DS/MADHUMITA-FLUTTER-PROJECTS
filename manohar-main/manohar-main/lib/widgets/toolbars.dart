import 'package:flutter/material.dart';

class Toolbars {
  /// Top AppBar for Editor Screen with Export/Save action button.
  static PreferredSizeWidget topEditorBar(BuildContext context, {required VoidCallback onExport}) {
    return AppBar(
      title: const Text('Edit Photo'),
      actions: [
        IconButton(
          icon: const Icon(Icons.save),
          tooltip: 'Save/Export',
          onPressed: onExport,
        ),
      ],
    );
  }

  /// Bottom Toolbar for brush, text, sticker/image, and layers.
  static Widget bottomEditorBar({
    required VoidCallback onBrush,
    required VoidCallback onText,
    required VoidCallback onImage,
    required VoidCallback onLayers,
  }) {
    return BottomAppBar(
      color: Colors.grey[100],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            icon: const Icon(Icons.brush),
            tooltip: 'Doodle',
            onPressed: onBrush,
          ),
          IconButton(
            icon: const Icon(Icons.text_fields),
            tooltip: 'Text',
            onPressed: onText,
          ),
          IconButton(
            icon: const Icon(Icons.image),
            tooltip: 'Sticker/Frame',
            onPressed: onImage,
          ),
          IconButton(
            icon: const Icon(Icons.layers),
            tooltip: 'Layers',
            onPressed: onLayers,
          ),
        ],
      ),
    );
  }
}
