
import 'dart:math';
import 'package:flutter/material.dart';

class RandomColorPage extends StatefulWidget {
  const RandomColorPage({super.key});

  @override
  State<RandomColorPage> createState() => _RandomColorPageState();
}

class _RandomColorPageState extends State<RandomColorPage> {
  Color _containerColor = Colors.blue;
  Color _textColor = Colors.white;
  Color _fabColor = Colors.blue;

  final Random _random = Random();

  // Generate random color
  Color _getRandomColor() {
    return Color.fromRGBO(
      _random.nextInt(256),
      _random.nextInt(256),
      _random.nextInt(256),
      1,
    );
  }

  // Get contrasting text color
  Color _getContrastingColor(Color backgroundColor) {
    double luminance = backgroundColor.computeLuminance();

    return luminance > 0.5 ? Colors.black : Colors.white;
  }

  // Generate complementary color
  Color _getComplementaryColor(Color color) {
    HSVColor hsvColor = HSVColor.fromColor(color);
    return hsvColor.withHue((hsvColor.hue + 180) % 360).toColor();
  }

  // Change all colors
  void _changeColors() {
    setState(() {
      _containerColor = _getRandomColor();
      _textColor = _getContrastingColor(_containerColor);
      _fabColor = _getComplementaryColor(_containerColor);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: _containerColor,
        child: Center(
          child: Text(
            'Tap the button to change colors!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _textColor,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _fabColor,
        foregroundColor: _getContrastingColor(_fabColor),
        onPressed: _changeColors,
        tooltip: 'Change Color',
        child: const Icon(Icons.color_lens),
      ),
    );
  }
}
