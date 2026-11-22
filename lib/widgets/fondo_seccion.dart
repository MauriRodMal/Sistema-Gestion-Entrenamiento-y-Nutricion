import 'package:flutter/material.dart';

class FondoSeccion extends StatelessWidget {
  final String imagen;
  final Widget child;
  final double opacidad;

  const FondoSeccion({
    super.key,
    required this.imagen,
    required this.child,
    this.opacidad = 0.60,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          imagen,
          fit: BoxFit.cover,
        ),
        Container(
          color: const Color(0xFFFDF8FF).withValues(alpha: opacidad),
        ),
        child,
      ],
    );
  }
}