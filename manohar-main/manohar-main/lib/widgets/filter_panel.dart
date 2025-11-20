import 'package:flutter/material.dart';

class FilterPanel extends StatelessWidget {
  final double brightness;
  final double contrast;
  final double saturation;
  final ValueChanged<double> onBrightnessChanged;
  final ValueChanged<double> onContrastChanged;
  final ValueChanged<double> onSaturationChanged;
  final VoidCallback onEdit;

  const FilterPanel({
    super.key,
    required this.brightness,
    required this.contrast,
    required this.saturation,
    required this.onBrightnessChanged,
    required this.onContrastChanged,
    required this.onSaturationChanged,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      color: Colors.white.withOpacity(0.9),
      child: SingleChildScrollView(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text('Filters', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            Row(
              children: [
                const Text('Brightness'),
                Expanded(
                  child: Slider(
                    min: 0,
                    max: 2,
                    value: brightness,
                    onChanged: onBrightnessChanged,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                const Text('Contrast'),
                Expanded(
                  child: Slider(
                    min: 0,
                    max: 2,
                    value: contrast,
                    onChanged: onContrastChanged,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                const Text('Saturation'),
                Expanded(
                  child: Slider(
                    min: 0,
                    max: 2,
                    value: saturation,
                    onChanged: onSaturationChanged,
                  ),
                ),
              ],
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.edit),
              label: const Text('Edit'),
              onPressed: onEdit,
            ),
          ],
        ),
      ),
    );
  }
}
