import 'package:flutter/material.dart';

class ChartWidget extends StatelessWidget {
  final String title;

  const ChartWidget({Key? key, this.title = "Spending Chart"}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        height: 200,
        alignment: Alignment.center,
        child: Text(
          "$title (Placeholder)",
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      ),
    );
  }
}
