import 'package:flutter/material.dart';

class AirGaugeRing extends StatelessWidget {
  final double? khaiValue;
  final Color color;
  final double size;
  const AirGaugeRing({super.key, required this.khaiValue, required this.color, this.size = 64});

  @override
  Widget build(BuildContext context) {
    final value = ((khaiValue ?? 0) / 500).clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size, height: size,
            child: CircularProgressIndicator(value: 1, strokeWidth: 6, color: color.withOpacity(0.12)),
          ),
          SizedBox(
            width: size, height: size,
            child: CircularProgressIndicator(value: value, strokeWidth: 6, color: color, backgroundColor: Colors.transparent),
          ),
          Text(khaiValue == null ? '-' : khaiValue!.toStringAsFixed(0),
              style: TextStyle(fontSize: size * 0.22, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}
