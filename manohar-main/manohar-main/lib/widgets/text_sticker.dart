import 'package:flutter/material.dart';

class TextSticker extends StatefulWidget {
  const TextSticker({super.key});

  @override
  State<TextSticker> createState() => _TextStickerState();
}

class _TextStickerState extends State<TextSticker> {
  String text = "Sample Sticker";
  Offset position = Offset(100, 100);

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: position.dy,
      left: position.dx,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            position += details.delta;
          });
        },
        child: Container(
          padding: EdgeInsets.all(8),
          color: Colors.yellowAccent,
          child: Text(text),
        ),
      ),
    );
  }
}
