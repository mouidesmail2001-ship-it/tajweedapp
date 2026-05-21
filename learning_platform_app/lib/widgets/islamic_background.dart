import 'package:flutter/material.dart';

class IslamicBackground extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final String? assetPath;

  const IslamicBackground({
    Key? key,
    required this.child,
    this.padding,
    this.assetPath,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0F2027),
            Color(0xFF203A43),
            Color(0xFF2C5364),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        image: assetPath != null
            ? DecorationImage(
                image: AssetImage(assetPath!),
                fit: BoxFit.cover,
                opacity: 0.12,
                filterQuality: FilterQuality.low,
              )
            : null,
      ),
      child: SafeArea(
        child: Padding(
          padding: padding ?? const EdgeInsets.all(16.0),
          child: child,
        ),
      ),
    );
  }
}
